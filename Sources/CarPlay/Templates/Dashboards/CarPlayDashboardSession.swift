#if !os(macOS)
import Combine
import Foundation
import HAKit
import Shared

/// Keeps the dashboards of one server up to date for the car: it reads what they are made of,
/// follows the states and says when something changed.
///
/// It is the car's counterpart of the phone's `NativeHomeViewModel`, made of the same pieces, and
/// doesn't depend on it: the car shows dashboards whether or not Native UI is switched on, and
/// whether or not the app is open on the phone.
@MainActor
final class CarPlayDashboardSession {
    enum Status: Equatable {
        case loading
        case ready
        /// The server has the page no more, or it is made in a way the app can't reproduce.
        case notSupported
    }

    private static let reloadDelay: Duration = .seconds(1)
    private static let regenerateDelay: Duration = .milliseconds(300)
    private static let connectionPollInterval: Duration = .seconds(1)
    private static let defaultLanguage = "en"

    let server: Server
    let context: DashboardContext
    let cameras: CarPlayDashboardCameras
    /// Sends whenever a page may look different: a state changed, or a dashboard was read.
    let changes = PassthroughSubject<Void, Never>()

    private let componentIcons = DashboardComponentIcons()
    private let generator = DashboardGenerator(strings: .app)
    private let subscriptions = DashboardSubscriptions()
    private var data = DashboardServerData()
    private var responses: [String: HADashboardValue] = [:]
    private var dashboardValues: [String: HADashboardValue] = [:]
    private var userDashboards: [String: HADashboard] = [:]
    /// The dashboards the server has answered about, drawable or not.
    private var answeredDashboards: Set<String> = []
    private var requestedDashboards: Set<String> = []
    private var dashboardTasks: [String: Task<Void, Never>] = [:]
    /// Whether the dashboards may have changed since they were read: they aren't followed between drives.
    private var hasOutdatedDashboards = true
    private var hasLoadedRegistries = false
    private var isShowingCachedData = false
    private var lastEntityCount = 0
    private var startTask: Task<Void, Never>?
    private var reloadTask: Task<Void, Never>?
    private var iconsTask: Task<Void, Never>?
    private var regenerateTask: Task<Void, Never>?
    /// The home's summaries whose page has something to control in it.
    private var actionableSummaries: Set<HomeSummary> = []

    /// How long after the server could not be read, or was still starting, it is asked again.
    private let retryDelay: Duration

    init(
        server: Server,
        cameras: CarPlayDashboardCameras? = nil,
        retryDelay: Duration = .seconds(5)
    ) {
        self.server = server
        self.cameras = cameras ?? CarPlayDashboardCameras()
        self.retryDelay = retryDelay
        self.context = DashboardContext(strings: .app, describer: .app(icons: componentIcons))
    }

    private var serverId: String {
        server.identifier.rawValue
    }

    private var loader: DashboardLoader {
        DashboardLoader(server: AppIntentDashboardServer(serverId: serverId))
    }

    private var fallbackLanguage: String {
        Bundle.main.preferredLocalizations.first ?? Self.defaultLanguage
    }

    // MARK: - Following the server

    /// Starts following the server. Does nothing when it already is.
    func start() {
        guard startTask == nil else { return }
        startTask = Task { [weak self] in
            await self?.restore()
            await self?.follow()
        }
    }

    /// Stops following the server, for when the car is disconnected. What was read stays.
    func stop() {
        cameras.stopPlayback()
        startTask?.cancel()
        startTask = nil
        reloadTask?.cancel()
        iconsTask?.cancel()
        regenerateTask?.cancel()
        dashboardTasks.values.forEach { $0.cancel() }
        dashboardTasks = [:]
        hasOutdatedDashboards = true
        subscriptions.cancelAll()
        save()
    }

    private func follow() async {
        // Right after launch the server's address is only known once the network was looked at.
        while Current.api(for: server) == nil {
            try? await Task.sleep(for: Self.connectionPollInterval)
            guard !Task.isCancelled else { return }
        }
        guard !Task.isCancelled, let api = Current.api(for: server) else { return }
        let connection = DashboardServerConnection(connection: api.connection)
        subscriptions.add(api.connection.caches.states().subscribe { [weak self] _, states in
            Task { @MainActor [weak self] in
                self?.apply(states)
            }
        })
        for event in NativeHomeServerEvent.allCases where event.effect != .repairs {
            subscriptions.add(connection.subscribe(to: event) { [weak self] in
                self?.serverDidSend(event)
            })
        }
        // The favorites, hidden entities and shortcuts of the home dashboard.
        for key in FrontendSystemDataKey.allCases {
            subscriptions.add(connection.subscribe(
                to: .frontendSystemData,
                data: ["key": key.rawValue]
            ) { [weak self] message in
                guard let self, hasLoadedRegistries, data.setSystemData(message["value"], for: key) else { return }
                scheduleRegenerate()
            })
        }
        api.connectWebSocketIfNeeded()
        await reload()
    }

    private func serverDidSend(_ event: NativeHomeServerEvent) {
        if event.effect == .dashboards {
            requestedDashboards.forEach { readDashboard(urlPath: $0) }
        } else {
            scheduleReload(after: Self.reloadDelay)
        }
    }

    private func scheduleReload(after delay: Duration) {
        reloadTask?.cancel()
        reloadTask = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            await self?.reload()
        }
    }

    private func reload() async {
        let known = await loader.serverResponses(over: responses)
        guard !Task.isCancelled else { return }
        data.applyServer(known)
        let fresh = await loader.registryResponses(
            over: known,
            components: data.components,
            fallbackLanguage: fallbackLanguage
        )
        guard !Task.isCancelled else { return }
        guard let fresh else {
            scheduleReload(after: retryDelay)
            return
        }
        responses = fresh
        data.applyRegistries(fresh)
        hasLoadedRegistries = true
        isShowingCachedData = false
        refreshIcons()
        regenerate()
        // One that couldn't be read is tried again with everything else.
        for urlPath in requestedDashboards where hasOutdatedDashboards || dashboardValues[urlPath] == nil {
            readDashboard(urlPath: urlPath)
        }
        hasOutdatedDashboards = false
        // A server still starting has only part of the home loaded.
        if !data.isRunning {
            scheduleReload(after: retryDelay)
        }
    }

    private func refreshIcons() {
        componentIcons.map = Current.entityComponentIcons().iconsMap(for: serverId) ?? componentIcons.map
        iconsTask?.cancel()
        iconsTask = Task { [weak self, server] in
            let map = await Current.entityComponentIcons().fetch(for: server)
            guard let self, let map, !map.isEmpty, !Task.isCancelled, map != componentIcons.map else { return }
            componentIcons.map = map
            changes.send()
        }
    }

    private func apply(_ states: HACachedStates) {
        // While what was saved is shown, a server that has sent nothing yet doesn't empty it.
        guard !states.all.isEmpty else { return }
        context.states.update(states)
        // Which entities there are decides what the home lists; the state they are in does not.
        if states.all.count != lastEntityCount {
            lastEntityCount = states.all.count
            if hasLoadedRegistries {
                scheduleRegenerate()
            }
        }
        changes.send()
    }

    /// Generates the dashboards again once a burst of changes is over.
    private func scheduleRegenerate() {
        regenerateTask?.cancel()
        regenerateTask = Task { [weak self] in
            try? await Task.sleep(for: Self.regenerateDelay)
            guard !Task.isCancelled else { return }
            self?.regenerate()
        }
    }

    private func regenerate() {
        generator.regenerate(context: context, data: data, fallbackLanguage: fallbackLanguage)
        actionableSummaries = Self.actionableSummaries(in: context.hass)
        // What a strategy makes of a dashboard depends on the registries too.
        for (urlPath, value) in dashboardValues {
            userDashboards[urlPath] = generator.userDashboard(from: value, context: context)
        }
        changes.send()
    }

    /// The summaries that lead to entities the car can control, or to cameras. Media players, batteries, energy and
    /// people are there to look at.
    static func actionableSummaries(in hass: HomeAssistantSnapshot) -> Set<HomeSummary> {
        var summaries = Set([HomeSummary.light, .climate, .security].filter { summary in
            summary.filters.find(in: hass).contains { entityId in
                let domain = Domain(entityId: entityId)
                return domain == .camera || domain?.isCarPlaySupported == true
            }
        })
        // The alerts open the security page.
        if summaries.contains(.security) {
            summaries.insert(.alerts)
        }
        return summaries
    }

    // MARK: - What is kept for the next drive

    /// Shows what was last read of the server, by the car or by the phone, until it answers: a car
    /// is often started where there is no network yet.
    private func restore() async {
        guard !hasLoadedRegistries else { return }
        let serverId = serverId
        let saved = await Task.detached(priority: .userInitiated) {
            NativeHomeCache.load(serverId: serverId)
        }.value
        guard let saved, !hasLoadedRegistries, !Task.isCancelled else { return }
        responses = saved.responses
        dashboardValues = saved.dashboards
        data.applyServer(saved.responses)
        data.applyRegistries(saved.responses)
        context.states.update(HACachedStates(entitiesDictionary: Dictionary(
            saved.entities.map { ($0.entityId, $0) },
            uniquingKeysWith: { first, _ in first }
        )))
        lastEntityCount = saved.entities.count
        componentIcons.map = Current.entityComponentIcons().iconsMap(for: serverId)
        hasLoadedRegistries = true
        isShowingCachedData = true
        regenerate()
    }

    private func save() {
        guard hasLoadedRegistries, !isShowingCachedData else { return }
        let cache = NativeHomeCache(
            responses: responses,
            dashboards: dashboardValues,
            entities: Array(context.states.all)
        )
        let serverId = serverId
        Task.detached(priority: .utility) {
            cache.save(serverId: serverId)
        }
    }

    // MARK: - Dashboards

    func isDashboard(_ urlPath: String) -> Bool {
        data.dashboardModes[urlPath] != nil
    }

    /// Reads the dashboard a page is on, when it is one of the user's and wasn't read yet.
    func prepare(_ page: CarPlayDashboardPage) {
        guard case let .dashboard(urlPath, _) = page, !requestedDashboards.contains(urlPath) else { return }
        requestedDashboards.insert(urlPath)
        // Before the server has answered, it is read as soon as it does.
        if hasLoadedRegistries, !hasOutdatedDashboards {
            readDashboard(urlPath: urlPath)
        }
    }

    private var isConnected: Bool {
        guard case .ready = Current.api(for: server)?.connection.state else { return false }
        return true
    }

    /// Reads a dashboard, in place of a read of it that is still under way: that one may have been
    /// answered from before the change this one is for.
    private func readDashboard(urlPath: String) {
        dashboardTasks[urlPath]?.cancel()
        dashboardTasks[urlPath] = Task { [weak self, loader, retryDelay] in
            var value = await loader.dashboardConfiguration(urlPath: urlPath)
            // No answer without a connection says nothing about the dashboard: what is shown of it stays,
            // and it is asked for again.
            while value == nil, self?.isConnected == false {
                try? await Task.sleep(for: retryDelay)
                guard !Task.isCancelled else { return }
                value = await loader.dashboardConfiguration(urlPath: urlPath)
            }
            guard let self, !Task.isCancelled else { return }
            answeredDashboards.insert(urlPath)
            dashboardValues[urlPath] = value
            userDashboards[urlPath] = value.flatMap { self.generator.userDashboard(from: $0, context: self.context) }
            changes.send()
        }
    }

    func status(of page: CarPlayDashboardPage) -> Status {
        guard hasLoadedRegistries else { return .loading }
        if view(for: page) != nil {
            // A server still starting has only part of the home loaded, or none.
            return data.isRunning ? .ready : .loading
        }
        switch page {
        case .home:
            return isShowingCachedData ? .loading : .notSupported
        case let .dashboard(urlPath, _):
            return answeredDashboards.contains(urlPath) ? .notSupported : .loading
        }
    }

    func sections(of page: CarPlayDashboardPage) -> [CarPlayDashboardSection] {
        guard let view = view(for: page) else { return [] }
        return CarPlayDashboardContentBuilder.sections(
            of: view,
            on: page,
            serverId: serverId,
            context: context,
            isDashboard: { [weak self] in self?.isDashboard($0) ?? false },
            isActionable: { [actionableSummaries] in actionableSummaries.contains($0) }
        )
    }

    func title(of page: CarPlayDashboardPage) -> String? {
        if let title = view(for: page)?.title, !title.isEmpty {
            return title
        }
        switch page {
        case let .home(viewPath):
            return HomeSummary(rawValue: viewPath).map { context.strings.home.label(for: $0) }
        case let .dashboard(urlPath, _):
            return userDashboards[urlPath]?.title ?? data.dashboardTitles[urlPath]
        }
    }

    /// The views to choose from on a page's dashboard, or none when there is no choice.
    func views(of page: CarPlayDashboardPage) -> [HADashboardView] {
        guard case let .dashboard(urlPath, _) = page, let dashboard = userDashboards[urlPath] else { return [] }
        let views = selectableViews(of: dashboard)
        return views.count > 1 ? views : []
    }

    /// The identifier of the view a page shows, which for a page without one is the first.
    func viewId(of page: CarPlayDashboardPage) -> String? {
        view(for: page)?.id
    }

    private func selectableViews(of dashboard: HADashboard) -> [HADashboardView] {
        dashboard.views.filter { view in
            !view.isSubview && view.isNativelyDrawable && view.visibility.includes(userId: data.user?.id)
        }
    }

    private func view(for page: CarPlayDashboardPage) -> HADashboardView? {
        switch page {
        case let .home(viewPath):
            // The overview is whichever view the home opens on.
            let path = viewPath == NativeHomePath.overview ? generator.home?.views.first?.id : viewPath
            return path.flatMap { generator.view(atPath: $0, context: context, data: data) }
        case let .dashboard(urlPath, viewPath):
            guard let dashboard = userDashboards[urlPath] else { return nil }
            let view = viewPath.map(dashboard.view(atPath:)) ?? selectableViews(of: dashboard).first
            return view.flatMap { $0.isNativelyDrawable ? $0 : nil }
        }
    }

    // MARK: - Acting

    /// Does what an entity is for: turns it on or off, opens it, runs it. In the car a tap on an
    /// automation runs it, also where its card is configured to toggle it.
    func performMainAction(entityId: String) async throws {
        if let domain = Domain(entityId: entityId), let service = domain.explicitMainAction {
            return try await perform(HADashboardServiceCall(
                domain: domain.serviceDomain,
                service: service.rawValue,
                target: ["entity_id": .string(entityId)]
            ))
        }
        _ = try await ToggleDashboardEntityAppIntent(
            serverId: serverId,
            entityId: entityId,
            state: context.states.state(entityId) ?? ""
        ).perform()
    }

    func perform(_ call: HADashboardServiceCall) async throws {
        _ = try await PerformDashboardActionAppIntent(
            serverId: serverId,
            action: "\(call.domain).\(call.service)",
            target: call.target?.jsonText,
            data: call.data?.jsonText
        ).perform()
    }
}
#endif
