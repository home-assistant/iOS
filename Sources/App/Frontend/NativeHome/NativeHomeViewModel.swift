import Alamofire
import Combine
import HAKit
import Shared
import SwiftUI

/// Keeps the native home in step with a server: reads what the home dashboard is generated from,
/// generates it, follows the states and registries as they change, and carries out what is tapped.
///
/// It does what the frontend's `ha-panel-home` does around `hui-root`. The dashboard itself is the
/// frontend's, ported: `LovelaceStrategyResolver` generates the same configuration the browser
/// would, and the same parser reads it that would read a dashboard written by hand.
@MainActor
final class NativeHomeViewModel: ObservableObject {
    /// The home dashboard: a list of views, each generated when it is opened. `nil` until the
    /// registries have been read.
    @Published private(set) var dashboard: LovelaceDashboard?
    /// The views pushed over the overview, by path.
    @Published var path: [String] = []
    /// True when the server could not be reached for what the dashboard is generated from.
    @Published private(set) var hasFailed = false
    /// True while the frontend underneath has a dialog up (its search, an editor, an entity's
    /// details). The native home steps aside for it and comes back when it closes.
    @Published private(set) var isFrontendDialogOpen = false
    /// The entity whose details are shown natively, over the dashboard.
    @Published var moreInfo: DashboardMoreInfoTarget?

    let context: DashboardContext
    let server: Server

    /// The web frontend the native home covers, which is where everything it does not draw itself
    /// opens. Set by whoever hosts the native home.
    weak var webViewController: WebViewController?

    private var resolvedViews: [String: LovelaceView] = [:]
    /// The view the frontend was on before there was a dashboard to show it in.
    private var pendingViewPath: String?
    private var hasStarted = false
    private var hasLoadedRegistries = false
    private var lastEntityCount = 0
    private var regenerateTask: Task<Void, Never>?
    private var reloadTask: Task<Void, Never>?
    private var discoveredFlowIds: Set<String> = []
    private let subscriptions = NativeHomeSubscriptions()
    private var featureObservation: AnyCancellable?
    /// Until when a dialog the native home asked the frontend for is waited for.
    private var expectedDialogDeadline: ContinuousClock.Instant?

    // What the dashboard is generated from, as last read from the server.
    private var areas: [DashboardArea] = []
    private var floors: [DashboardFloor] = []
    private var devices: [DashboardDevice] = []
    private var entityRegistry: [DashboardEntityRegistryEntry] = []
    private var panels: Set<String> = []
    private var components: Set<String> = []
    private var user: DashboardUser?
    private var isRunning = true
    private var isRecoveryMode = false
    private var temperatureUnit = "°C"
    private var energyPreferences: DashboardEnergyPreferences?
    private var predictedCommonControls: [String]?
    /// The frontend's system data, by key: the user's favorites, hidden entities and shortcuts.
    private var systemData: [String: LovelaceValue] = [:]
    private var iconsMap: EntityComponentIconsMap?

    /// The registries change in bursts (a device added is a device and a dozen entities), so
    /// reading them again waits for the burst to end.
    private static let reloadDelay: Duration = .seconds(1)
    private static let regenerateDelay: Duration = .milliseconds(300)
    private static let retryDelay: Duration = .seconds(5)
    private static let connectionPollInterval: Duration = .seconds(1)
    /// The sources of a config flow that mean "a device was discovered": the frontend's
    /// `DISCOVERY_SOURCES`.
    private static let discoverySources: Set<String> = [
        "bluetooth", "dhcp", "discovery", "hardware", "hassio", "homekit", "integration_discovery", "mqtt", "ssdp",
        "usb", "zeroconf",
    ]
    /// The keys of the frontend's system data the home dashboard is configured by.
    private static let systemDataKeys = ["home", "security", "maintenance", "climate", "light"]
    /// The attributes of a state the strategies read. The rest stays out of the snapshot, which is
    /// rebuilt from every entity of the server.
    private static let strategyAttributes = ["device_class", "supported_features", "supported_color_modes", "entity_id"]

    init(server: Server) {
        self.server = server
        self.context = DashboardContext(serverId: server.identifier.rawValue)
        context.perform = { [weak self] request in
            self?.handle(request)
        }
        context.loadImage = { [weak self] source in
            await self?.image(for: source)
        }
        // Switched off, there is nothing left to keep in step with the server for.
        self.featureObservation = NativeHomeState.shared.$isEnabled
            .removeDuplicates()
            .sink { [weak self] isEnabled in
                if !isEnabled {
                    self?.stop()
                }
            }
    }

    private var connection: NativeHomeConnection? {
        Current.api(for: server).map { NativeHomeConnection(connection: $0.connection) }
    }

    // MARK: - Loading

    /// Starts following the server. Safe to call every time the native home appears.
    func start() async {
        guard !hasStarted else {
            return
        }
        hasStarted = true
        // Right after launch the server may not have a connection yet: its URL is only known
        // once the network has been looked at.
        var pendingAPI = Current.api(for: server)
        while pendingAPI == nil {
            try? await Task.sleep(for: Self.connectionPollInterval)
            guard !Task.isCancelled else {
                hasStarted = false
                return
            }
            pendingAPI = Current.api(for: server)
        }
        guard let api = pendingAPI else {
            return
        }
        let connection = NativeHomeConnection(connection: api.connection)

        subscriptions.add(api.connection.caches.states().subscribe { [weak self] _, states in
            Task { @MainActor [weak self] in
                self?.apply(states)
            }
        })
        for event in [
            "area_registry_updated",
            "floor_registry_updated",
            "device_registry_updated",
            "entity_registry_updated",
            "panels_updated",
        ] {
            subscriptions.add(connection.subscribe(toEvent: event) { [weak self] in
                self?.scheduleReload()
            })
        }
        subscriptions.add(connection.subscribe(toEvent: "repairs_issue_registry_updated") { [weak self] in
            Task { [weak self] in
                await self?.loadRepairs()
            }
        })
        // The user's favorites, hidden entities and shortcuts, which they edit in the frontend. A
        // subscription answers with the value as it is, which is not a change.
        for key in Self.systemDataKeys {
            let token = connection.subscribe(
                "frontend/subscribe_system_data",
                data: ["key": key]
            ) { [weak self] message in
                guard let self, hasLoadedRegistries, systemData[key] != message["value"] else {
                    return
                }
                systemData[key] = message["value"]
                regenerate()
            }
            subscriptions.add(token)
        }

        await reload()
    }

    /// Stops following the server, for when the feature is switched off. What was loaded stays,
    /// so switching it back on shows the home at once while it is read again.
    func stop() {
        subscriptions.cancelAll()
        reloadTask?.cancel()
        regenerateTask?.cancel()
        discoveredFlowIds = []
        context.discoveredDevicesCount = nil
        hasStarted = false
    }

    /// Reads everything the dashboard is generated from, then generates it.
    func reload() async {
        guard let connection else {
            hasFailed = dashboard == nil
            return
        }
        hasFailed = false

        // Which commands are worth sending depends on who the user is and what the server runs.
        async let configValue = connection.value("get_config")
        async let userValue = connection.value("auth/current_user")
        let (config, currentUser) = await (configValue, userValue)
        if let config {
            components = Set(config["components"]?.stringArrayValue ?? [])
            isRunning = config["state"]?.stringValue.map { $0 == "RUNNING" } ?? true
            isRecoveryMode = config["recovery_mode"]?.boolValue ?? false
            temperatureUnit = config["unit_system"]?["temperature"]?.stringValue ?? temperatureUnit
        }
        if let currentUser, let id = currentUser["id"]?.stringValue {
            user = DashboardUser(
                id: id,
                name: currentUser["name"]?.stringValue,
                isAdmin: currentUser["is_admin"]?.boolValue ?? false
            )
        }

        async let areasValue = connection.value("config/area_registry/list")
        async let floorsValue = connection.value("config/floor_registry/list")
        async let devicesValue = connection.value("config/device_registry/list")
        async let entitiesValue = connection.value("config/entity_registry/list_for_display")
        async let panelsValue = connection.value("get_panels")
        // Asking for these on a server that does not run the integration is an error in its log.
        let hasEnergy = components.contains("energy")
        let hasUsagePrediction = components.contains("usage_prediction")
        let server = server
        async let energyValue = hasEnergy ? connection.value("energy/get_prefs") : nil
        async let predictionValue = hasUsagePrediction ? connection.value("usage_prediction/common_control") : nil
        async let savedSettings = systemData(connection: connection)
        async let icons = Current.entityComponentIcons().fetch(for: server)

        guard let areasValue = await areasValue, let entitiesValue = await entitiesValue else {
            // Without areas and entities there is no home to draw. What is on screen stays, and
            // the server is asked again shortly: right after launch it may not be reachable yet.
            hasFailed = dashboard == nil
            scheduleReload(after: Self.retryDelay)
            return
        }
        areas = DashboardArea.list(from: areasValue)
        entityRegistry = DashboardEntityRegistryEntry.list(fromDisplayList: entitiesValue)
        floors = await floorsValue.map(DashboardFloor.list(from:)) ?? []
        devices = await devicesValue.map(DashboardDevice.list(from:)) ?? []
        panels = await Set(panelsValue?.objectValue?.keys.map { $0 } ?? [])
        energyPreferences = await energyValue.map(DashboardEnergyPreferences.init(value:))
        predictedCommonControls = await predictionValue?["entities"]?.stringArrayValue
        systemData = await savedSettings
        iconsMap = await icons
        hasLoadedRegistries = true
        regenerate()

        if user?.isAdmin == true {
            await loadRepairs()
            subscribeToDiscoveredDevices(connection: connection)
        }
    }

    /// Reads the settings the user saved for the home dashboard in the frontend.
    private func systemData(connection: NativeHomeConnection) async -> [String: LovelaceValue] {
        var data: [String: LovelaceValue] = [:]
        await withTaskGroup(of: (String, LovelaceValue?).self) { group in
            for key in Self.systemDataKeys {
                group.addTask {
                    await (key, connection.value("frontend/get_system_data", data: ["key": key])?["value"])
                }
            }
            for await (key, value) in group {
                data[key] = value
            }
        }
        return data
    }

    /// The `strategy:` mapping the frontend's home panel builds from the user's saved settings.
    private var strategyOptions: LovelaceValue {
        let home = systemData["home"]
        return [
            "type": "home",
            "home_panel": true,
            "favorite_entities": home?["favorite_entities"] ?? .null,
            "hide_welcome_message": home?["hide_welcome_message"] ?? .null,
            "hide_suggested_entities": home?["hide_suggested_entities"] ?? .null,
            "shortcuts": home?["shortcuts"] ?? .null,
            "alert_entities": systemData["security"]?["alert_entities"] ?? .null,
            "security_hidden_entities": systemData["security"]?["hidden"] ?? .null,
            "maintenance_hidden_entities": systemData["maintenance"]?["hidden"] ?? .null,
            "climate_hidden_entities": systemData["climate"]?["hidden"] ?? .null,
            "light_hidden_entities": systemData["light"]?["hidden"] ?? .null,
        ]
    }

    private func loadRepairs() async {
        guard user?.isAdmin == true,
              let issues = await connection?.value("repairs/list_issues")?["issues"]?.arrayValue else {
            return
        }
        context.repairsCount = issues.filter { $0["ignored"]?.boolValue != true }.count
    }

    /// Follows the config flows in progress, which is where a discovered device waits to be set up.
    private func subscribeToDiscoveredDevices(connection: NativeHomeConnection) {
        guard context.discoveredDevicesCount == nil else {
            return
        }
        context.discoveredDevicesCount = 0
        let token = connection.subscribe(
            "config_entries/flow/subscribe"
        ) { [weak self] messages in
            guard let self else {
                return
            }
            for message in messages.arrayValue ?? [] {
                guard let flowId = message["flow_id"]?.stringValue else {
                    continue
                }
                if message["type"]?.stringValue == "removed" {
                    discoveredFlowIds.remove(flowId)
                } else if let source = message["flow"]?["context"]?["source"]?.stringValue,
                          Self.discoverySources.contains(source) {
                    discoveredFlowIds.insert(flowId)
                }
            }
            context.discoveredDevicesCount = discoveredFlowIds.count
        }
        subscriptions.add(token)
    }

    /// - Parameter delay: how long to wait first. `nil` is the usual wait for a burst of changes to
    ///   end.
    private func scheduleReload(after delay: Duration? = nil) {
        reloadTask?.cancel()
        reloadTask = Task { [weak self] in
            try? await Task.sleep(for: delay ?? Self.reloadDelay)
            guard !Task.isCancelled else {
                return
            }
            await self?.reload()
        }
    }

    // MARK: - States

    private func apply(_ states: HACachedStates) {
        context.states.update(states)
        // An entity appearing or going away changes what the dashboard lists. A state changing
        // does not: the cards read states as they draw.
        let count = states.all.count
        guard count != lastEntityCount else {
            return
        }
        lastEntityCount = count
        guard hasLoadedRegistries else {
            return
        }
        regenerateTask?.cancel()
        regenerateTask = Task { [weak self] in
            try? await Task.sleep(for: Self.regenerateDelay)
            guard !Task.isCancelled else {
                return
            }
            self?.regenerate()
        }
    }

    // MARK: - Generating

    private func regenerate() {
        let hass = HomeAssistantSnapshot(
            states: context.states.all.map { entity in
                let attributes = entity.attributes.dictionary
                var kept: [String: LovelaceValue] = [:]
                for key in Self.strategyAttributes {
                    if let value = attributes[key] {
                        kept[key] = LovelaceValue(any: value)
                    }
                }
                return DashboardEntityState(entityId: entity.entityId, state: entity.state, attributes: kept)
            },
            entities: entityRegistry,
            devices: devices,
            areas: areas,
            floors: floors,
            panels: panels,
            components: components,
            user: user,
            isRunning: isRunning,
            isRecoveryMode: isRecoveryMode,
            energyPreferences: energyPreferences,
            predictedCommonControls: predictedCommonControls
        )
        context.update(hass: hass, iconsMap: iconsMap, temperatureUnit: temperatureUnit)
        resolvedViews = [:]
        dashboard = resolver.homeDashboard(options: strategyOptions)
        // An area that was removed takes its view with it.
        path = path.filter { viewPath in
            dashboard?.view(atPath: viewPath) != nil
        }
        if let viewPath = pendingViewPath {
            pendingViewPath = nil
            show(viewPath: viewPath)
        }
    }

    private var resolver: LovelaceStrategyResolver {
        LovelaceStrategyResolver(hass: context.hass, strings: .app)
    }

    /// A view of the dashboard with its content generated, or `nil` when it has no such view.
    func view(atPath viewPath: String) -> LovelaceView? {
        if let resolved = resolvedViews[viewPath] {
            return resolved
        }
        guard let view = dashboard?.view(atPath: viewPath) else {
            return nil
        }
        let resolved = resolver.view(view)
        resolvedViews[viewPath] = resolved
        return resolved
    }

    /// The view the dashboard opens on.
    var rootView: LovelaceView? {
        dashboard?.views.first.flatMap { view(atPath: $0.id) }
    }

    // MARK: - Staying in step with the frontend

    /// The view the native home is showing, as a path of the home dashboard.
    var currentViewPath: String {
        path.last ?? NativeHomePath.overview
    }

    /// Shows the view the frontend moved to, when it moved on its own (a link, a notification).
    func show(viewPath: String) {
        guard dashboard != nil else {
            // Not generated yet: the view is opened as soon as there is a dashboard to find it in.
            pendingViewPath = viewPath
            return
        }
        guard viewPath != currentViewPath else {
            return
        }
        if viewPath == NativeHomePath.overview || viewPath == dashboard?.views.first?.id {
            path = []
        } else if dashboard?.view(atPath: viewPath) != nil {
            path = [viewPath]
        }
    }

    /// Opens a path in the web frontend, which shows through as soon as the path leaves the home
    /// dashboard.
    func openFrontendPath(_ path: String) {
        webViewController?.openSidebarPath(path)
    }

    // MARK: - The frontend's dialogs

    /// How often the frontend is asked whether it has a dialog up.
    private static let dialogPollInterval: Duration = .milliseconds(350)
    /// How long a dialog the native home asked for is given to appear before it is given up on.
    private static let dialogOpenTimeout: Duration = .seconds(3)

    /// Follows the frontend's dialogs for as long as the task it is called from lives, which is
    /// for as long as the frontend is on the home dashboard.
    ///
    /// A dialog can be opened from outside the native home too (the tab bar's search), and the
    /// frontend reports none of them but an entity's details, so it is asked.
    func watchFrontendDialogs() async {
        while !Task.isCancelled {
            let isOpen = await frontendHasDialog()
            if isOpen {
                expectedDialogDeadline = nil
            }
            // A dialog the native home just asked for counts as open until it shows or times out.
            let isExpected = expectedDialogDeadline.map { $0 > ContinuousClock.now } ?? false
            if isFrontendDialogOpen != (isOpen || isExpected) {
                isFrontendDialogOpen = isOpen || isExpected
            }
            try? await Task.sleep(for: Self.dialogPollInterval)
        }
        isFrontendDialogOpen = false
    }

    private func frontendHasDialog() async -> Bool {
        guard let webViewController else {
            return false
        }
        return await withCheckedContinuation { continuation in
            webViewController.evaluateJavaScript(WebViewJavascriptCommands.isFrontendDialogOpen) { result, _ in
                continuation.resume(returning: result as? Bool ?? false)
            }
        }
    }

    /// Steps aside at once for a dialog the native home is about to ask the frontend for, rather
    /// than when the next poll notices it.
    private func expectFrontendDialog() {
        expectedDialogDeadline = ContinuousClock.now + Self.dialogOpenTimeout
        isFrontendDialogOpen = true
    }

    /// Opens the frontend's search.
    func showSearch() {
        guard let webViewController else {
            return
        }
        expectFrontendDialog()
        webViewController.webViewGestureHandler.handleGestureAction(.quickSearch)
    }

    /// Whether the server has Assist to open.
    var hasAssist: Bool {
        context.hass.components.contains("conversation")
    }

    func showAssist() {
        guard let webViewController else {
            return
        }
        webViewController.webViewExternalMessageHandler.showAssist(
            server: server,
            pipeline: "",
            autoStartRecording: false
        )
    }

    /// What the frontend's "Edit" entry is for a view of the home dashboard, when the user may
    /// edit it: the overview and each area have an editor, the other views do not.
    func editTitle(forViewPath viewPath: String) -> String? {
        guard context.hass.user?.isAdmin == true else {
            return nil
        }
        if viewPath == NativeHomePath.overview || viewPath == dashboard?.views.first?.id {
            return L10n.NativeHome.Menu.editOverview
        }
        return viewPath.hasPrefix("areas-") ? L10n.NativeHome.Menu.editArea : nil
    }

    /// Opens the frontend's editor for the view on screen. The editors are the frontend's dialogs,
    /// so the native home steps aside for them like for any other.
    func edit() {
        guard let webViewController else {
            return
        }
        expectFrontendDialog()
        webViewController.evaluateJavaScript(WebViewJavascriptCommands.editHomePanel) { [weak self] result, _ in
            guard result as? Bool != true else {
                return
            }
            Current.Log.error("Native home: the frontend's home editor could not be opened")
            Task { @MainActor [weak self] in
                self?.expectedDialogDeadline = nil
            }
        }
    }

    /// Takes the page underneath out of the accessibility tree while the native home covers it.
    /// It shows the same dashboard, so VoiceOver would otherwise read every card twice.
    func setFrontendCovered(_ isCovered: Bool) {
        webViewController?.view.accessibilityElementsHidden = isCovered
    }

    // MARK: - An entity's details

    /// Opens the frontend's dialog for an entity, over the page the native home is showing: for
    /// the domains with no native details, and for what the native ones leave to it (history, the
    /// entity's settings). The native home steps aside while it is open.
    func showFrontendMoreInfo(entityId: String) {
        moreInfo = nil
        let page = NativeHomePath.frontendPath(forViewPath: currentViewPath)
        openFrontendPath("\(page)?\(AppConstants.QueryItems.openMoreInfoDialog.rawValue)=\(entityId)")
    }

    // MARK: - Acting on a tap

    private func handle(_ request: DashboardActionRequest) {
        Current.Log.verbose("Native home: \(request)")
        switch request {
        case let .navigate(navigationPath):
            navigate(to: navigationPath)
        case let .moreInfo(entityId):
            if DashboardMoreInfoView.isNative(context.states.entity(entityId)) {
                moreInfo = DashboardMoreInfoTarget(entityId: entityId)
            } else {
                showFrontendMoreInfo(entityId: entityId)
            }
        case let .toggle(entityId):
            toggle(entityId: entityId)
        case let .performAction(call):
            connection?.callService(call)
        case let .openURL(urlString):
            if urlString.hasPrefix("/") {
                openFrontendPath(urlString)
            } else if let url = URL(string: urlString) {
                UIApplication.shared.open(url)
            }
        case .assist:
            showAssist()
        case let .homePanel(event):
            switch event["home_panel"]?["type"]?.stringValue {
            case "add_integration":
                openFrontendPath("/config/integrations/dashboard/add")
            case "assign_area":
                if let deviceId = event["home_panel"]?["device_id"]?.stringValue {
                    openFrontendPath("/config/devices/device/\(deviceId)")
                }
            default:
                break
            }
        }
    }

    private func navigate(to navigationPath: String) {
        if let viewPath = NativeHomePath.viewPath(forNavigationPath: navigationPath),
           dashboard?.view(atPath: viewPath) != nil {
            if viewPath == dashboard?.views.first?.id {
                path = []
            } else if viewPath != currentViewPath {
                path.append(viewPath)
            }
        } else if navigationPath.hasPrefix("/") {
            openFrontendPath(navigationPath)
        } else {
            // A view of this dashboard the native home does not draw.
            openFrontendPath("/\(NativeHomePath.panel)/\(navigationPath)")
        }
    }

    private func toggle(entityId: String) {
        guard let api = Current.api(for: server) else {
            return
        }
        let state = context.states.state(entityId) ?? ""
        let request: HATypedRequest<HAResponseVoid>
        if let domain = Domain(rawValue: DashboardEntityState.domain(of: entityId)),
           let mainAction = HATypedRequest<HAResponseVoid>.executeMainAction(
               domain: domain,
               entityId: entityId,
               state: state
           ) {
            request = mainAction
        } else {
            request = HATypedRequest<HAResponseVoid>(request: .init(
                type: "call_service",
                data: ["domain": "homeassistant", "service": "toggle", "target": ["entity_id": entityId]]
            ))
        }
        api.connection.send(request) { result in
            if case let .failure(error) = result {
                Current.Log.error("Native home: toggling \(entityId) failed: \(error)")
            }
        }
    }

    // MARK: - Pictures

    private func image(for source: DashboardImageSource) async -> UIImage? {
        guard let api = Current.api(for: server) else {
            return nil
        }
        switch source {
        case let .camera(entityId):
            return try? await api.getCameraSnapshot(cameraEntityID: entityId).asyncValue()
        case let .serverPath(path):
            guard let baseURL = await server.activeURL(), let url = URL(string: path, relativeTo: baseURL) else {
                return nil
            }
            return await withCheckedContinuation { continuation in
                api.manager.request(url).validate().responseData { response in
                    continuation.resume(returning: response.data.flatMap(UIImage.init(data:)))
                }
            }
        }
    }
}
