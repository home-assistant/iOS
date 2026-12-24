import Combine
import Shared
import UIKit

/// Keeps the TV's dashboards in step with a server: reads what they are drawn from, follows the
/// states and registries as they change, and carries out what the remote selects.
///
/// It is the counterpart of the iPhone app's `NativeHomeViewModel`, over the same runtime: the
/// loader asks the server through the same App Intents, and the same generator makes the dashboards.
@MainActor
final class TVHomeModel: ObservableObject {
    enum Status {
        case loading
        case ready
        /// The server cannot be reached, and there is nothing from last time to show.
        case unreachable
    }

    /// One of the user's own dashboards, as a tab.
    struct UserDashboard: Identifiable {
        let urlPath: String
        let title: String
        let icon: MaterialDesignIcons
        let dashboard: HADashboard
        /// Whether it is a tab. One that is hidden from the sidebar is still gone to from a card.
        let isInSidebar: Bool

        var id: String {
            urlPath
        }
    }

    @Published private(set) var status: Status = .loading
    /// Whether what is drawn is from last time, and the server has yet to answer.
    @Published private(set) var isStale = false
    /// Whether the server is there, being reached, or has been away for a while.
    @Published private(set) var connectionPhase: NativeHomeConnectionMonitor.Phase = .waiting
    @Published private(set) var home: HADashboard?
    @Published private(set) var userDashboards: [UserDashboard] = []
    @Published private(set) var theme: ResolvedTheme = .dark
    /// The areas of the home, by floor.
    @Published private(set) var areaGroups: [TVAreaGroup] = []
    /// Which of them the TV is in. `nil` until the user has been asked.
    @Published private(set) var areaChoice: TVAreaStore.Choice?
    /// Whether the TV is to be dark. A theme that is only light or only dark is so all the same.
    var isDark = true {
        didSet {
            if isDark != oldValue {
                updateTheme()
            }
        }
    }

    /// The entity whose details are shown.
    @Published var details: DashboardEntityObservable?
    @Published var alert: TVHomeAlert?
    /// The page a link asks for, until the home shows it.
    @Published var linkedRoute: TVRoute?

    let server: Server
    let context: DashboardContext
    /// Goes to a page. Set by whoever shows the pages, which knows the one it is on.
    var navigate: (_ path: String) -> Void = { _ in }

    private let loader: DashboardLoader
    private let generator = DashboardGenerator(strings: .app)
    private let icons = TVEntityIcons()
    private let subscriptions = DashboardSubscriptions()
    private var data = DashboardServerData()
    private let areaStore: TVAreaStore
    private let topShelf: TVTopShelf
    private var responses: [String: HADashboardValue] = [:]
    private var dashboardValues: [String: HADashboardValue] = [:]
    private var settings: [TVFrontendSetting: HADashboardValue] = [:]
    /// Counts the times the dashboards were asked for, so that an earlier answer does not replace a later one.
    private var dashboardsRequest = 0
    private var lastViews: [TVRoute: HADashboardView] = [:]
    private var entityCount = 0
    private var hasStarted = false
    /// Whether the app is in the background, where it has no connection.
    private var isPaused = false
    private var hasRegistries = false
    /// Whether a new token was asked for since the TV was last connected.
    private var hasRenewedToken = false
    private var reloadTask: Task<Void, Never>?
    private var regenerateTask: Task<Void, Never>?
    private var dashboardsTask: Task<Void, Never>?
    private var connectionObserver: AnyCancellable?
    private var reconnectionObserver: AnyCancellable?
    private let isConnected: () -> Bool
    /// How long the server has been away, which decides when to say so.
    private let monitor: NativeHomeConnectionMonitor
    private var monitorObserver: AnyCancellable?

    /// The registries change in bursts: reading them again waits for the burst to end.
    private static let reloadDelay: Duration = .seconds(1)
    private static let retryDelay: Duration = .seconds(5)
    private static let regenerateDelay: Duration = .milliseconds(300)
    private static let dashboardsDelay: Duration = .milliseconds(300)

    private var fallbackLanguage: String {
        Bundle.main.preferredLocalizations.first ?? "en"
    }

    init(
        server: Server,
        monitor: NativeHomeConnectionMonitor? = nil,
        defaults: UserDefaults = .standard,
        topShelf: TVTopShelf? = nil,
        isConnected: (() -> Bool)? = nil
    ) {
        let monitor = monitor ?? NativeHomeConnectionMonitor()
        self.server = server
        self.isConnected = isConnected ?? {
            if case .ready = server.connection.state {
                true
            } else {
                false
            }
        }
        self.monitor = monitor
        self.areaStore = TVAreaStore(serverId: server.identifier.rawValue, defaults: defaults)
        self.areaChoice = areaStore.choice
        self.topShelf = topShelf ?? TVTopShelf()
        self.loader = DashboardLoader(server: AppIntentDashboardServer(serverId: server.identifier.rawValue))
        self.context = DashboardContext(strings: .app, describer: icons.describer)
        context.perform = { [weak self] in self?.handle($0) }
        let serverId = server.identifier.rawValue
        context.loadImageData = { source in
            let (camera, path): (String?, String?) = switch source {
            case let .camera(entityId): (entityId, nil)
            case let .serverPath(path): (nil, path)
            }
            return try? await GetDashboardPictureAppIntent(serverId: serverId, cameraEntityId: camera, path: path)
                .perform().value?.data
        }
        // A picture picked from the media browser, or uploaded for behind a dashboard.
        context.resolveMediaAddress = { contentId in
            let data = (try? JSONEncoder().encode(["media_content_id": contentId])) ?? Data()
            let reply = try? await BrowseMediaAppIntent(
                serverId: serverId,
                command: .resolveMediaSource,
                dataJSON: String(decoding: data, as: UTF8.self)
            ).perform().value
            return HADashboardValue(jsonText: reply ?? nil).flatMap(ResolvedMedia.init(value:))?.url
        }
        let client = DashboardCardClient(serverId: serverId) { server.connection }
        context.loadStateHistory = { await client.stateHistory(of: $0, hours: $1) }
        context.loadStatisticsDuringPeriod = { await client.statisticsDuringPeriod($0) }
        context.loadStatisticDuringPeriod = { await client.statisticDuringPeriod($0) }
        context.loadStatisticsMetadata = { await client.statisticsMetadata($0) }
        context.loadEnergyInfo = {
            let reply = try? await GetEnergyInfoAppIntent(serverId: serverId).perform().value
            return HADashboardValue(jsonText: reply ?? nil).map(EnergyInfo.init(value:)) ?? EnergyInfo()
        }
        context.loadLogbook = { await client.logbook(of: $0, hours: $1) }
        context.todoItems = { client.todoItems(of: $0) }
        context.timerListTimers = { client.timerListTimers(of: $0) }
        context.calendarEvents = { client.calendarEvents(of: $0, from: $1, to: $2) }
        self.monitorObserver = monitor.$phase.removeDuplicates().sink { [weak self] in self?.connectionPhase = $0 }
        let connection = DashboardServerConnection(connection: server.connection)
        context.renderTemplate = { request in
            AsyncStream { continuation in
                let token = connection.subscribe(
                    to: .renderTemplate,
                    data: request.data.mapValues(\.anyValue),
                    failed: { _ in continuation.finish() },
                    handler: { value in
                        if let result = DashboardTemplateResult(value: value) {
                            continuation.yield(result)
                        }
                    }
                )
                continuation.onTermination = { _ in token.cancel() }
            }
        }
    }

    /// Whether what is drawn is the home as it is now. It is drawn without colour when it is not.
    var isCurrent: Bool {
        !isStale && connectionPhase == .ready
    }

    /// What to say over the pages about a server that has been away for a while. `nil` while there is
    /// nothing to say, or no page to say it over.
    var connectionNotice: String? {
        status == .ready && connectionPhase == .lost
            ? L10n.NativeHome.Connection.disconnected(server.info.name)
            : nil
    }

    /// The user's dashboards that are tabs.
    var sidebarDashboards: [UserDashboard] {
        userDashboards.filter(\.isInSidebar)
    }

    // MARK: - The TV's own area

    /// The area the TV is in, if it is in one the home still has.
    var area: DashboardArea? {
        guard case let .area(id) = areaChoice else {
            return nil
        }
        return areaGroups.lazy.flatMap(\.areas).first { $0.areaId == id }
    }

    /// What was chosen, for the home as it is now: an area that is gone is none.
    var currentAreaChoice: TVAreaStore.Choice? {
        guard areaChoice != nil else {
            return nil
        }
        return area.map { TVAreaStore.Choice.area(id: $0.areaId) } ?? TVAreaStore.Choice.none
    }

    /// The TV's area as the home shows it.
    var featuredArea: TVFeaturedArea? {
        guard let area else {
            return nil
        }
        let path = "areas-\(area.areaId)"
        return view(for: .home(viewPath: path)).map {
            TVFeaturedArea(name: area.name, icon: area.icon, path: path, view: $0)
        }
    }

    /// Whether to ask which area the TV is in: once, when the home as it is now has any.
    var asksForArea: Bool {
        areaChoice == nil && status == .ready && !isStale && !areaGroups.isEmpty
    }

    /// - Parameter areaId: `nil` for none of them.
    func chooseArea(_ areaId: String?) {
        let choice = areaId.map { TVAreaStore.Choice.area(id: $0) } ?? TVAreaStore.Choice.none
        areaStore.save(choice)
        areaChoice = choice
        updateTopShelf()
    }

    /// Forgets the choice, for whoever signs in next, and takes the areas off the Top Shelf.
    func forgetArea() {
        areaStore.remove()
        topShelf.clear()
    }

    func updateAreas(floors: [DashboardFloor], areas: [DashboardArea]) {
        let groups = TVAreaGroup.groups(floors: floors, areas: areas)
        if groups != areaGroups {
            areaGroups = groups
        }
    }

    private func updateAreas() {
        updateAreas(floors: data.floors, areas: data.areas)
        updateTopShelf()
    }

    /// What is drawn from last time is on the Top Shelf already, and its pictures are the server's. Once
    /// stopped, what was still being read must not put the areas back after the user signed out.
    private func updateTopShelf() {
        guard hasStarted, !isStale, hasRegistries else {
            return
        }
        topShelf.show(areaGroups, first: area?.areaId) { [context] path in
            await context.loadImageData(.serverPath(path))
        }
    }

    // MARK: - Links

    /// Goes to the page a link leads to, over whatever is shown.
    func open(_ url: URL) {
        guard let route = TVLink.route(for: url) else {
            return
        }
        details = nil
        alert = nil
        linkedRoute = route
    }

    // MARK: - Following the server

    /// Shows what there was last time, then connects and brings it up to date. Safe to call again.
    func start() async {
        guard !hasStarted else {
            return
        }
        hasStarted = true
        monitor.begin()
        await restore()
        follow()
        monitor.follow(server.connection)
        await connect()
        await reload()
    }

    /// Finds where the server is, and connects to it there. The user may have signed out by the time it is
    /// found.
    private func connect() async {
        await server.findAddress()
        guard hasStarted, !isPaused, !Task.isCancelled else {
            return
        }
        server.connection.connect()
    }

    func stop() {
        subscriptions.cancelAll()
        reloadTask?.cancel()
        regenerateTask?.cancel()
        dashboardsTask?.cancel()
        connectionObserver = nil
        reconnectionObserver = nil
        monitor.stop()
        server.connection.disconnect()
        hasStarted = false
    }

    /// The app went to the background. It saves what is drawn and leaves the server: a TV that sleeps would
    /// come back with a connection that looks open and is not, and miss what changed meanwhile.
    func pause() {
        save()
        isPaused = true
        server.connection.disconnect()
    }

    /// The app came back to the front. Everything is read again once the TV is connected.
    func resume() async {
        isPaused = false
        guard hasStarted, case .disconnected = server.connection.state else {
            return
        }
        await connect()
    }

    /// Saves what is drawn for the next launch.
    func save() {
        guard hasStarted, hasRegistries, !isStale else {
            return
        }
        let contents = DashboardCacheContents(
            // With what the tabs come from, which are in their place at the next launch before it is read.
            responses: responses.merging(
                settings.filter(\.key.isOfSidebar).map { ($0.rawValue, $1) }
            ) { $1 },
            dashboards: dashboardValues,
            entities: Array(context.states.all)
        )
        TVHomeCache.save(contents, serverId: server.identifier.rawValue)
    }

    private func follow() {
        subscriptions.add(server.connection.caches.states().subscribe { [weak self] _, states in
            Task { @MainActor [weak self] in
                self?.apply(states)
            }
        })
        let connection = DashboardServerConnection(connection: server.connection)
        for event in TVHomeEvent.allCases {
            subscriptions.add(connection.subscribe(to: .events, data: ["event_type": event.rawValue]) { [weak self] _ in
                self?.serverDidSend(event)
            })
        }
        for setting in TVFrontendSetting.allCases {
            subscriptions.add(connection.subscribe(
                to: setting.subscription,
                data: ["key": setting.key],
                // Each time the TV connects to a server that knows no such subscription.
                failed: { [weak self] _ in self?.read(setting) }
            ) { [weak self] message in
                self?.serverDidSend(message["value"], for: setting)
            })
        }
        for key in FrontendSystemDataKey.allCases {
            // The favorites and hidden entities the user sets up in the frontend.
            subscriptions.add(connection.subscribe(
                to: .frontendSystemData,
                data: ["key": key.rawValue]
            ) { [weak self] message in
                guard let self, hasRegistries, data.setSystemData(message["value"], for: key) else {
                    return
                }
                regenerate()
            })
        }
        connectionObserver = NotificationCenter.default
            .publisher(for: HAConnectionState.didTransitionToStateNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.connectionDidChange()
            }
        // What was changed while the TV was away is not told afterwards: it is read again. The first time
        // is the start's own.
        reconnectionObserver = monitor.opened.dropFirst().sink { [weak self] in
            self?.scheduleReload()
        }
    }

    private func serverDidSend(_ event: TVHomeEvent) {
        switch event.effect {
        case .home: scheduleReload()
        case .dashboards: scheduleDashboardsReload()
        }
    }

    /// Takes what the frontend keeps: as it is at first, then each time it changes.
    func serverDidSend(_ value: HADashboardValue?, for setting: TVFrontendSetting) {
        let value = value ?? .null
        let previous = settings.updateValue(value, forKey: setting)
        guard previous != value else {
            return
        }
        if setting.isOfSidebar {
            makeUserDashboards()
        } else if previous != nil {
            // As it is at first, it is among what is read anyway.
            scheduleReload()
        }
    }

    private func read(_ setting: TVFrontendSetting) {
        guard setting.isOfSidebar else {
            return
        }
        Task { [weak self, serverId = server.identifier.rawValue] in
            if let value = await setting.read(serverId: serverId) {
                self?.serverDidSend(value, for: setting)
            }
        }
    }

    private func connectionDidChange() {
        switch server.connection.state {
        case .ready:
            hasRenewedToken = false
        case .disconnected(reason: .waitingToReconnect):
            // A server that stopped answering where it was may answer at its other address.
            Task { await server.findAddress() }
        case .disconnected(reason: .rejected) where !hasRenewedToken:
            // Once for each time the TV was connected: a server that takes the new token and still
            // turns the connection down would be asked for ever.
            hasRenewedToken = true
            Task {
                // Away from the front, it is connected once the app is back.
                if await server.renewRejectedToken(), hasStarted, !isPaused {
                    server.connection.connect()
                }
            }
        case .connecting, .authenticating, .disconnected:
            break
        }
    }

    private func reload() async {
        let known = await loader.serverResponses(over: responses)
        data.applyServer(known)
        let fresh = await loader.registryResponses(
            over: known,
            components: data.components,
            fallbackLanguage: fallbackLanguage
        )
        guard !Task.isCancelled, hasStarted else {
            return
        }
        guard let fresh else {
            // Without areas and entities there is no home. What is on the screen stays.
            if home == nil {
                status = .unreachable
            }
            scheduleReload(after: Self.retryDelay)
            return
        }
        responses = fresh
        data.applyRegistries(fresh)
        await icons.load(serverId: server.identifier.rawValue)
        showCurrent()
        await loadUserDashboards()
        save()
    }

    /// Draws what was read of the server, which is the home as it is now.
    func showCurrent() {
        hasRegistries = true
        isStale = false
        regenerate()
        status = .ready
    }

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

    /// Reads the user's dashboards again: one is saved several times in a row while it is edited.
    private func scheduleDashboardsReload() {
        dashboardsTask?.cancel()
        dashboardsTask = Task { [weak self] in
            try? await Task.sleep(for: Self.dashboardsDelay)
            guard !Task.isCancelled else {
                return
            }
            await self?.loadUserDashboards()
            self?.save()
        }
    }

    private func apply(_ states: HACachedStates) {
        context.states.update(states)
        // An entity appearing or going changes what the home lists. A state changing does not: the
        // cards read states as they draw.
        guard states.all.count != entityCount else {
            return
        }
        entityCount = states.all.count
        guard hasRegistries else {
            return
        }
        regenerateTask?.cancel()
        regenerateTask = Task { [weak self] in
            try? await Task.sleep(for: Self.regenerateDelay)
            if !Task.isCancelled {
                self?.regenerate()
            }
        }
    }

    /// Draws the home as it was the last time.
    func restore() async {
        let saved = await TVHomeCache.load(serverId: server.identifier.rawValue)
        guard let saved, home == nil else {
            return
        }
        draw(saved)
    }

    /// Draws a home that was kept, until the server answers.
    func draw(_ saved: DashboardCacheContents) {
        responses = saved.responses
        for setting in TVFrontendSetting.allCases where setting.isOfSidebar {
            settings[setting] = saved.responses[setting.rawValue]
        }
        dashboardValues = saved.dashboards
        data.applyServer(saved.responses)
        data.applyRegistries(saved.responses)
        context.states.update(HACachedStates(entitiesDictionary: Dictionary(
            saved.entities.map { ($0.entityId, $0) },
            uniquingKeysWith: { first, _ in first }
        )))
        entityCount = saved.entities.count
        hasRegistries = true
        isStale = true
        regenerate()
        status = .ready
    }

    // MARK: - The dashboards

    private func regenerate() {
        generator.regenerate(context: context, data: data, fallbackLanguage: fallbackLanguage)
        home = generator.home
        updateAreas()
        updateTheme()
        makeUserDashboards()
    }

    /// The user's theme, light or dark as chosen on this TV rather than in their profile, which is about
    /// their browser.
    private func updateTheme() {
        var settings = data.themeSettings ?? ThemeSettings()
        settings.dark = isDark
        theme = ThemeEngine.appTheme(
            themes: data.themes,
            settings: settings,
            prefersDark: isDark,
            isRecoveryMode: data.isRecoveryMode
        )
    }

    /// Reads every dashboard of the user's.
    private func loadUserDashboards() async {
        dashboardsRequest += 1
        let request = dashboardsRequest
        var values: [String: HADashboardValue] = [:]
        let loader = loader
        await withTaskGroup(of: (String, HADashboardValue?).self) { group in
            for urlPath in dashboardPaths {
                group.addTask { await (urlPath, loader.dashboardConfiguration(urlPath: urlPath)) }
            }
            for await (urlPath, value) in group {
                // One that could not be asked for stays as it was.
                values[urlPath] = value ?? (isConnected() ? nil : dashboardValues[urlPath])
            }
        }
        guard !Task.isCancelled, request == dashboardsRequest else {
            return
        }
        dashboardValues = values
        makeUserDashboards()
    }

    private func makeUserDashboards() {
        let sidebar = Set(sidebarPaths)
        userDashboards = dashboardPaths.compactMap { urlPath in
            guard let value = dashboardValues[urlPath],
                  let dashboard = generator.userDashboard(from: value, context: context),
                  !dashboard.views.isEmpty else {
                return nil
            }
            let title = urlPath == TVSidebar.overview ? nil : data.dashboardTitles[urlPath]
            return UserDashboard(
                urlPath: urlPath,
                title: title ?? dashboard.title ?? L10n.TvApp.Tab.overview,
                // What the frontend's sidebar shows for a dashboard without an icon of its own.
                icon: MaterialDesignIcons(
                    serversideValueNamed: data.dashboardIcons[urlPath] ?? "",
                    fallback: .viewDashboardIcon
                ),
                dashboard: dashboard,
                isInSidebar: sidebar.contains(urlPath)
            )
        }
    }

    /// The addresses of the user's dashboards: those in the sidebar, then the others.
    private var dashboardPaths: [String] {
        let sidebar = sidebarPaths
        let others = Set(data.dashboardTitles.keys).union([TVSidebar.overview]).subtracting(sidebar)
        return sidebar + others.sorted()
    }

    private var sidebarPaths: [String] {
        TVSidebar.dashboards(panels: responses[DashboardServerData.Key.panels], settings: settings)
    }

    /// What a page drew before the server had no such view any more.
    func lastView(for route: TVRoute) -> HADashboardView? {
        lastViews[route]
    }

    /// What a page draws, or `nil` when the server has no such view any more.
    func view(for route: TVRoute) -> HADashboardView? {
        let view = currentView(for: route)
        if let view {
            lastViews[route] = view
        }
        return view
    }

    /// What is behind every view of a page's dashboard that has nothing of its own.
    func background(for route: TVRoute) -> HADashboardBackground? {
        switch route {
        case .home: home?.background
        case let .dashboard(urlPath, _): userDashboards.first { $0.urlPath == urlPath }?.dashboard.background
        }
    }

    private func currentView(for route: TVRoute) -> HADashboardView? {
        switch route {
        case let .home(viewPath):
            if viewPath == NativeHomePath.overview, let root = home?.views.first {
                return generator.view(atPath: root.id, context: context, data: data)
            }
            return generator.view(atPath: viewPath, context: context, data: data)
        case let .dashboard(urlPath, viewPath):
            let dashboard = userDashboards.first { $0.urlPath == urlPath }?.dashboard
            return viewPath.map { dashboard?.view(atPath: $0) } ?? dashboard?.views.first
        }
    }

    /// Where a path a card navigates to leads from a page.
    func route(path: String, from current: TVRoute) -> TVRoute? {
        TVRoute(path: path, from: current, dashboards: Set(userDashboards.map(\.urlPath)))
            .flatMap { view(for: $0) == nil ? nil : $0 }
    }

    // MARK: - Acting

    private func handle(_ request: DashboardActionRequest) {
        switch request {
        case let .navigate(path, _):
            navigate(path)
        case let .openURL(path) where path.hasPrefix("/"):
            navigate(path)
        case let .moreInfo(entityId):
            details = context.states.observable(for: entityId)
        case let .toggle(entityId):
            let intent = ToggleDashboardEntityAppIntent(
                serverId: server.identifier.rawValue,
                entityId: entityId,
                state: context.states.state(entityId) ?? ""
            )
            run { _ = try await intent.perform() }
        case let .performAction(call):
            let intent = PerformDashboardActionAppIntent(
                serverId: server.identifier.rawValue,
                action: "\(call.domain).\(call.service)",
                target: call.target?.jsonText,
                data: call.data?.jsonText
            )
            run { _ = try await intent.perform() }
        case let .confirm(request):
            alert = .confirm(request, question: context.confirmationText(for: request))
        case .openURL, .assist, .homePanel, .unsupported, .unsupportedFeature, .unavailable:
            alert = .unavailable
        }
    }

    private func run(_ action: @escaping () async throws -> Void) {
        // Not kept for later: a light that turns on by itself when the server is back, long after the
        // press, is worse than one that did not.
        // What the pages show of the connection is behind it by a moment, so it is the connection that is
        // asked.
        guard isConnected() else {
            alert = .failed(reason: L10n.NativeHome.Connection.disconnected(server.info.name))
            return
        }
        Task {
            do {
                try await action()
            } catch {
                Current.Log.error("An action failed: \(error)")
                alert = .failed(reason: error.localizedDescription)
            }
        }
    }
}
