import Combine
import HADashboardPanelsKit
import HAKit
import PromiseKit
import Shared
import SwiftUI

/// Keeps the native dashboards in step with a server and puts their pieces together: it reads
/// what they are drawn from, generates the home dashboard, follows the states and registries as
/// they change, and hands each tap to whoever carries it out.
///
/// The pieces each have one job. ``DashboardLoader`` asks the server (through
/// ``AppIntentDashboardServer``), ``DashboardServerData`` holds what it answered,
/// ``DashboardGenerator`` makes the dashboards of it, ``NativeHomeRouter`` knows where the user is
/// and what is presented,
/// ``DashboardServerClient`` answers what the cards ask of the server, and ``NativeHomeCache``
/// keeps a copy for the next launch. There is no web frontend behind any of it: what the app does
/// not draw itself yet is said, by name, and nothing stands in for it.
///
/// It does what the frontend's `ha-panel-home` does around `hui-root`. The dashboard itself is the
/// frontend's, ported: `HADashboardStrategyResolver` generates the same configuration the browser
/// would, and the same parser reads it that would read a dashboard written by hand.
@MainActor
final class NativeHomeViewModel: ObservableObject {
    /// The home dashboard: a list of views, each generated when it is opened. `nil` until the
    /// registries have been read.
    @Published private(set) var dashboard: HADashboard?
    /// True when the server could not be reached for what the dashboard is generated from.
    @Published private(set) var hasFailed = false
    /// The server's notifications to its users, the newest first.
    @Published private(set) var notifications: [NativeHomeNotification] = []
    private var notificationStream = NativeHomeNotificationStream()
    /// True while what is drawn was saved from the last launch and the server has yet to answer.
    @Published private(set) var isShowingCachedData = false
    /// True from the moment the server could not be read until it is: what is drawn, if anything,
    /// is what it last said.
    @Published private(set) var isOutOfReach = false
    /// True while Home Assistant is still starting. The home is drawn all the same, from what
    /// the server has loaded so far, and a bar over the tabs says the rest is on its way.
    @Published private(set) var isServerStarting = false
    /// The state the server's core said it was in when it last answered. The pages' own word for
    /// it would be wrong: the home is drawn while the server starts as if it ran.
    @Published private(set) var coreState: ServerCoreState = .running
    /// What follows the server's startup: what there is to say of it, and how far it has come.
    @Published private(set) var startup = StartupProgressTracker()
    /// Whether the startup's details are shown over the pages.
    @Published var isShowingStartupDetails = false {
        didSet {
            guard isShowingStartupDetails != oldValue else { return }
            if isShowingStartupDetails {
                startup.detailsOpened()
            } else {
                startup.detailsClosed()
                scheduleStartupNoticeEnd()
            }
        }
    }

    /// The subscription to the server's startup that is held, by the tracker's number for it.
    private var heldStartupSubscription: Int?
    private var startupTask: Task<Void, Never>?
    private var startupNoticeTask: Task<Void, Never>?
    /// How the server's connection is doing, as ``connectionMonitor`` counts it.
    @Published private(set) var connectionPhase: NativeHomeConnectionMonitor.Phase = .waiting
    private let connectionMonitor: NativeHomeConnectionMonitor
    /// Whether the phone gathers its bars at the side of the screen, where a bar's items are
    /// labels. Whoever hosts the pages says so.
    @Published var usesVerticalBar = false
    /// The theme the native home is drawn in: the one the user chose in their profile, or the
    /// server's default, as the frontend applies it. `nil` until the server's are known.
    @Published private(set) var themePalette: HAThemePalette?
    /// The mode the theme draws in whatever the device's, `nil` to follow it.
    @Published private(set) var themeColorScheme: ColorScheme?
    /// The pages of the server's sidebar, for the search to find. Whoever hosts the pages lists them.
    var sidebarSearchItems: () -> [DashboardSearchItem] = { [] }
    /// The sidebar or the page that is opened on was changed from one of the app's pages: whoever
    /// lists the sidebar's pages reads them again.
    var onSidebarChanged: (() -> Void)?
    /// The user's own dashboards, by the first component of their address, with how each is kept
    /// on the server ("storage" or "yaml").
    @Published private(set) var dashboardModes: [String: String] = [:]
    /// The pages that are a web page and stay one, by the first component of their address.
    @Published private(set) var webPanels: [String: DashboardWebPanel] = [:]
    /// The ones of them read so far that are written out card by card. A dashboard generated by a
    /// strategy, or one that could not be read, is not here: it has no native version yet.
    @Published private(set) var userDashboards: [String: HADashboard] = [:]
    /// The ones the server has been asked for and has answered about, drawable or not: what
    /// tells a dashboard still being read from one there is nothing to draw of.
    @Published private(set) var answeredDashboards: Set<String> = []
    /// The ones of them read so far that are the map, generated by the frontend's map strategy:
    /// the app draws the map itself.
    @Published private(set) var mapDashboards: Set<String> = []

    let context: DashboardContext
    let server: Server
    /// Where the user is and what is presented over the dashboards. A change to it is a change to
    /// this object as well, for the views that watch this one.
    let router: NativeHomeRouter

    /// What the app's own screens are presented over (a widget's editor, the car screen's
    /// settings): the frontend the app coordinator drives, set by whoever hosts the pages.
    weak var overlayPresenter: AppOverlayPresenter? {
        didSet { addToHandler.webViewController = overlayPresenter }
    }

    /// What the profile's "Log out" does: the app's servers, and logging out of one, are in its
    /// own settings, which whoever hosts the pages opens.
    var onLogOut: (() -> Void)?

    private let addToHandler = EntityAddToHandler()
    private let client: DashboardServerClient
    /// The server, for the pages the native home hosts.
    var serverClient: DashboardServerClient {
        client
    }

    /// The integrations' icons, as the server has them: kept here so each is read once.
    let brandIcons: DashboardBrandIcons

    /// What the home dashboard is generated from, as last read from the server.
    private var data = DashboardServerData()
    /// The server's answers the dashboard was last generated from, as they came, by a name for
    /// each: what is saved for the next launch.
    private var responses: [String: HADashboardValue] = [:]
    /// The configuration of each of the user's dashboards read so far, as it came.
    private(set) var dashboardValues: [String: HADashboardValue] = [:]
    /// The cards being dragged to other places, one after the other. One for every window: each has a
    /// native home of its own, and may show the same dashboard.
    static let cardMoves = DashboardCardMoveQueue()
    /// What generates the dashboards from the server's answers.
    let generator = DashboardGenerator(strings: .app)
    /// The dashboards being read, which a second caller waits for rather than reading again.
    private var dashboardLoads: [String: Task<Void, Never>] = [:]
    /// The dashboards asked for before the server could be asked, which are read once it can.
    private var awaitedDashboards: Set<String> = []
    /// The connection was away: the dashboards read before may have been changed meanwhile.
    private var hasOutdatedDashboards = false
    private var hasStarted = false
    /// True once the server has been asked for the first time since following it began: from
    /// then on a connection that comes back is a reason to read it again.
    private var isFollowingServer = false
    /// Counts the times following the server was stopped. Work that was waiting on the server
    /// when it was stops there: it finds the count changed.
    private var generation = 0
    private var hasLoadedRegistries = false
    /// The states as the server last sent them, whatever of them is drawn.
    private var serverStates: HACachedStates?
    private var lastEntityCount = 0
    /// The server's component icons, which the dashboards' describer reads each time it is asked
    /// for an icon.
    private let componentIcons: DashboardComponentIcons
    private var iconsMap: EntityComponentIconsMap? {
        get { componentIcons.map }
        set { componentIcons.map = newValue }
    }

    /// The devices the integrations discovered, waiting to be set up, by their flow.
    @Published private(set) var discoveredFlows: [String: DiscoveredFlow] = [:]
    private var saveTask: Task<Void, Never>?
    private var regenerateTask: Task<Void, Never>?
    private var reloadTask: Task<Void, Never>?
    private var iconsTask: Task<Void, Never>?
    private let subscriptions = DashboardSubscriptions()
    private var observations: Set<AnyCancellable> = []

    /// The registries change in bursts (a device added is a device and a dozen entities), so
    /// reading them again waits for the burst to end.
    private static let reloadDelay: Duration = .seconds(1)
    private static let regenerateDelay: Duration = .milliseconds(300)
    private static let retryDelay: Duration = .seconds(5)
    /// The language the server's names are read in when the app has none of its own to ask for.
    private static let defaultLanguage = "en"
    private static let connectionPollInterval: Duration = .seconds(1)
    /// How long what was read is left to settle before it is saved for the next launch.
    private static let saveDelay: Duration = .seconds(2)

    init(server: Server, connectionMonitor: NativeHomeConnectionMonitor? = nil) {
        self.server = server
        self.connectionMonitor = connectionMonitor ?? NativeHomeConnectionMonitor()
        // The frontend puts a card that says to wait where the home would be while the server
        // starts. The app draws the home and says it over the tab bar instead.
        generator.drawsHomeWhileStarting = true
        let componentIcons = DashboardComponentIcons()
        self.componentIcons = componentIcons
        let context = DashboardContext(
            strings: .app,
            describer: .app(icons: componentIcons)
        )
        // Drawn by the iOS renderer: a change of states is animated, a tap that acts is felt.
        context.connectRenderer()
        let client = DashboardServerClient(server: server)
        self.context = context
        self.client = client
        self.brandIcons = DashboardBrandIcons { await client.imageData(for: $0) }
        self.router = NativeHomeRouter(context: context)
        router.dataSource = self
        context.perform = { [weak self] request in
            self?.handle(request)
        }
        // What the cards ask of the server.
        context.loadImageData = { await client.imageData(for: $0) }
        // A picture picked from the media browser, for behind a dashboard: where the server has it.
        context.resolveMediaAddress = { try? await client.resolveMedia(contentId: $0).get().url }
        context.loadHistory = { await client.history(of: $0, hours: $1) }
        context.loadStateHistory = { await client.stateHistory(of: $0, hours: $1) }
        context.loadLogbook = { await client.logbook(of: $0, hours: $1) }
        context.loadLogbookContext = { contextId, until in
            // `resolveLogbookChain`: the day before, by context; the server sends it oldest first.
            await client.logbook(
                of: [],
                // No end, as the frontend asks: what the context did after the entry is in it too.
                in: DateInterval(
                    start: until.addingTimeInterval(-24 * 3600),
                    end: max(Date(), until.addingTimeInterval(1))
                ),
                contextId: contextId
            ).map { $0.reversed() }
        }
        context.loadPreviousState = { entityId, before in
            let history = await client.stateHistory(
                of: [entityId],
                in: DateInterval(start: before.addingTimeInterval(-0.001), end: before)
            )
            return history?[entityId]?.first?.state
        }
        context.loadStatistics = { await client.statistics(of: $0, hours: $1) }
        context.loadStatisticsDuringPeriod = { await client.statisticsDuringPeriod($0) }
        context.loadStatisticDuringPeriod = { await client.statisticDuringPeriod($0) }
        context.loadStatisticsMetadata = { await client.statisticsMetadata($0) }
        context.forecasts = { client.forecasts(of: $0, type: $1) }
        context.todoItems = { client.todoItems(of: $0) }
        context.timerListTimers = { client.timerListTimers(of: $0) }
        context.calendarEvents = { client.calendarEvents(of: $0, from: $1, to: $2) }
        context.renderTemplate = { client.renderTemplate($0) }
        context.changeCalendarEvent = { await client.changeCalendarEvent($0) }
        context.moveTodoItem = { await client.moveTodoItem(entityId: $0, uid: $1, previousUid: $2) }
        context.loadDashboardConfiguration = { [weak self] in
            await self?.loader?.dashboardConfiguration(urlPath: $0)
        }
        context.loadRelatedItems = { await client.relatedItems(of: $0) }
        context.loadEntitySettings = { await client.entitySettings(of: $0) }
        context.loadConvertibleUnits = { await client.convertibleUnits(for: $0, deviceClass: $1) }
        context.loadAutomaticEntityId = { await client.automaticEntityId(of: $0) }
        context.loadScriptConfiguration = { await client.scriptConfiguration(of: $0) }
        context.saveEntitySettings = { await client.saveEntitySettings(of: $0, changes: $1) }
        context.removeEntity = { await client.removeEntity($0) }
        // What the app itself can add an entity to.
        context.loadAddToActions = { [weak self] in await self?.addToActions(for: $0) ?? [] }
        context.performAddToAction = { [weak self] in self?.performAddToAction($0, entityId: $1) }
        // Whoever watches this object sees where the user is too.
        router.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &observations)
        // The server's translations name the device classes.
        context.$presenter
            .sink { NativeHomeWords.nameDeviceClasses(in: $0.wording.translations) }
            .store(in: &observations)
        // Switched off, there is nothing left to keep in step with the server for.
        NativeHomeState.shared.$isEnabled
            .removeDuplicates()
            .sink { [weak self] isEnabled in
                if !isEnabled {
                    self?.stop()
                }
            }
            .store(in: &observations)
        // The states as they are when the app is left are the ones the next launch opens on.
        NotificationCenter.default
            .publisher(for: UIApplication.didEnterBackgroundNotification)
            .sink { [weak self] _ in
                self?.save()
            }
            .store(in: &observations)
        followConnectionPhase()
    }

    deinit {
        // What the server tells of its startup is asked for no longer.
        startupTask?.cancel()
    }

    /// The questions to the server, which can only be asked once it has a connection.
    private var loader: DashboardLoader? {
        Current.api(for: server) == nil ? nil : DashboardLoader(
            server: AppIntentDashboardServer(serverId: server.identifier.rawValue)
        )
    }

    private var connection: DashboardServerConnection? {
        Current.api(for: server).map { DashboardServerConnection(connection: $0.connection) }
    }

    // MARK: - Following the server

    /// Starts following the server. Safe to call every time the native home appears.
    func start() async {
        guard !hasStarted else {
            return
        }
        hasStarted = true
        let generation = generation
        // The time the server takes to be reached counts from here.
        objectWillChange.send()
        connectionMonitor.begin()
        // What was drawn last time shows while the server is reached.
        await restore()
        // Right after launch the server may not have a connection yet: its URL is only known
        // once the network has been looked at.
        var pendingAPI = Current.api(for: server)
        while pendingAPI == nil, generation == self.generation {
            try? await Task.sleep(for: Self.connectionPollInterval)
            guard !Task.isCancelled else {
                if generation == self.generation {
                    hasStarted = false
                }
                return
            }
            pendingAPI = Current.api(for: server)
        }
        // Switched off while waiting: nothing is followed.
        guard let api = pendingAPI, generation == self.generation else {
            return
        }
        let connection = DashboardServerConnection(connection: api.connection)
        connectionMonitor.follow(api.connection)

        subscriptions.add(api.connection.caches.states().subscribe { [weak self] _, states in
            Task { @MainActor [weak self] in
                self?.apply(states)
            }
        })
        for event in NativeHomeServerEvent.allCases {
            subscriptions.add(connection.subscribe(to: event) { [weak self] in
                self?.serverDidSend(event)
            })
        }
        // The user's favorites, hidden entities and shortcuts, which they edit in the frontend. A
        // subscription answers with the value as it is, which is not a change.
        for key in FrontendSystemDataKey.allCases {
            let token = connection
                .subscribe(to: .frontendSystemData, data: ["key": key.rawValue]) { [weak self] message in
                    guard let self, hasLoadedRegistries, data.setSystemData(message["value"], for: key) else {
                        return
                    }
                    regenerate()
                }
            subscriptions.add(token)
        }

        // The server's notifications: what there is, then each one as it comes and goes.
        notificationStream = NativeHomeNotificationStream()
        subscriptions.add(connection.subscribe(to: .persistentNotifications) { [weak self] message in
            guard let self else { return }
            notifications = notificationStream.apply(message)
        })

        await reload()
        isFollowingServer = generation == self.generation
    }

    /// Something changed on the server that the dashboards are drawn from: it is read again.
    private func serverDidSend(_ event: NativeHomeServerEvent) {
        switch event.effect {
        case .registries:
            scheduleReload()
        case .dashboards:
            for urlPath in knownDashboards {
                Task { [weak self] in
                    await self?.rereadDashboard(urlPath: urlPath)
                }
            }
        case .repairs:
            Task { [weak self] in
                await self?.loadRepairs()
            }
        }
    }

    /// Every dashboard read so far. The ones there was nothing to draw of are among them, and the
    /// map: either may have become a dashboard written card by card.
    private var knownDashboards: Set<String> {
        answeredDashboards.union(userDashboards.keys).union(mapDashboards)
    }

    /// Stops following the server, for when the feature is switched off. What was loaded stays,
    /// so switching it back on shows the home at once while it is read again.
    func stop() {
        generation += 1
        subscriptions.cancelAll()
        reloadTask?.cancel()
        regenerateTask?.cancel()
        iconsTask?.cancel()
        saveTask?.cancel()
        discoveredFlows = [:]
        context.discoveredDevicesCount = nil
        hasStarted = false
        isFollowingServer = false
        connectionMonitor.stop()
        isOutOfReach = false
        isServerStarting = false
        serverStates = nil
        stopFollowingStartup()
        // Nothing of the home is kept on the device once the feature is off.
        isShowingCachedData = false
        NativeHomeCache.remove(serverId: server.identifier.rawValue)
    }

    /// Reads everything the dashboard is generated from, then generates it.
    func reload() async {
        guard let loader else {
            hasFailed = dashboard == nil
            isOutOfReach = true
            return
        }
        hasFailed = false
        let generation = generation

        // Which commands are worth sending depends on who the user is and what the server runs.
        let known = await loader.serverResponses(over: responses)
        // Switched off while the server answered: what it said is not applied.
        guard generation == self.generation else {
            return
        }
        data.applyServer(known)
        let fresh = await loader.registryResponses(
            over: known,
            components: data.components,
            fallbackLanguage: Bundle.main.preferredLocalizations.first ?? Self.defaultLanguage
        )
        guard generation == self.generation else {
            return
        }
        guard let fresh else {
            serverDidNotAnswer()
            return
        }
        await draw(fresh, generation: generation)
    }

    /// The server could not be read. Without areas and entities there is no home to draw: what is
    /// on screen stays, and the server is asked again shortly, since right after launch it may
    /// not be reachable yet.
    private func serverDidNotAnswer() {
        hasFailed = dashboard == nil
        isOutOfReach = true
        // What an unreachable server last said about starting is not what it is doing now.
        isServerStarting = false
        scheduleReload(after: Self.retryDelay)
    }

    /// Draws the home from what the server has just answered, unless it is still starting and
    /// there is a home on screen to keep meanwhile.
    private func draw(_ fresh: [String: HADashboardValue], generation: Int) async {
        isOutOfReach = false
        // Said only of a server that has just answered: the answers kept from last time may be
        // from while it was starting.
        if isServerStarting == data.isRunning {
            isServerStarting = !data.isRunning
        }
        coreStateDidChange(to: data.coreState)
        // A server still starting has only part of the home loaded. What is already drawn, from
        // last time or from before the server restarted, stays until it has all of it.
        if isServerStarting, dashboard != nil {
            scheduleReload(after: Self.retryDelay)
            return
        }
        responses = fresh
        applyRegistries(fresh)
        // The icons the app already has are used at once. Asking for them again does not hold the
        // dashboard up: it can be a while coming, and a home drawn with last launch's icons is
        // better than none.
        iconsMap = Current.entityComponentIcons().iconsMap(for: server.identifier.rawValue) ?? iconsMap
        refreshIcons()
        hasLoadedRegistries = true
        let isFirstAnswer = isShowingCachedData
        isShowingCachedData = false
        // What was kept drawn while the server was awaited makes way for what it says now.
        if let serverStates {
            context.states.update(serverStates)
            lastEntityCount = serverStates.all.count
        }
        regenerate()
        scheduleSave()
        // The user's dashboards from before the server could be reached, and the ones asked for
        // meanwhile, are read now that it can. A read still under way may be from before.
        let isOutdated = isFirstAnswer || hasOutdatedDashboards
        hasOutdatedDashboards = false
        for urlPath in awaitedDashboards.union(isOutdated ? knownDashboards : []) {
            Task { [weak self] in
                await self?.rereadDashboard(urlPath: urlPath)
            }
        }

        if data.user?.isAdmin == true {
            await loadRepairs()
            if let connection, generation == self.generation {
                subscribeToDiscoveredDevices(connection: connection)
            }
        }
        // A server still starting is asked again shortly, should the word that it has started
        // not arrive: what it loads meanwhile is drawn as it comes.
        if isServerStarting, generation == self.generation {
            scheduleReload(after: Self.retryDelay)
        }
    }

    private func applyRegistries(_ responses: [String: HADashboardValue]) {
        data.applyRegistries(responses)
        if data.dashboardModes != dashboardModes {
            dashboardModes = data.dashboardModes
        }
        if data.webPanels != webPanels {
            webPanels = data.webPanels
        }
    }

    /// Asks the server for its component icons, and draws the home again when they are the first
    /// it has.
    private func refreshIcons() {
        iconsTask?.cancel()
        iconsTask = Task { [weak self, server] in
            let map = await Current.entityComponentIcons().fetch(for: server)
            guard let self, let map, !map.isEmpty, !Task.isCancelled, map != iconsMap else {
                return
            }
            iconsMap = map
            if hasLoadedRegistries {
                regenerate()
            }
        }
    }

    /// The devices the integrations discovered, named as the integrations name them.
    func discoveredDevices() async -> DiscoveredDevicesPage {
        let flows = Array(discoveredFlows.values)
        let presenter = context.presenter
        let translations = await loader?.configTranslations(
            language: presenter.language.identifier,
            integrations: Array(Set(flows.map(\.handler)))
        ) ?? [:]
        return DiscoveredDevicesPage(flows: flows, translations: translations) { domain in
            translations["component.\(domain).title"] ?? presenter.integrationName(domain)
        }
    }

    /// Ignores a device an integration discovered. The error to say when it failed.
    func ignore(_ row: DiscoveredDeviceRow) async -> String? {
        let error = await client.ignoreConfigFlow(row.flow.flowId, title: row.title)
        if error == nil {
            discoveredFlows[row.flow.flowId] = nil
            context.discoveredDevicesCount = discoveredFlows.count
        }
        return error
    }

    /// The issues the integrations raised and what they call them, for the repairs page. `nil`
    /// when the server could not be asked.
    func repairs() async -> RepairsPage? {
        await loader?.repairs(language: context.presenter.language.identifier)
    }

    /// Ignores an issue, or stops ignoring it, and counts the repairs again for the summary. The
    /// error to say when it failed.
    func setIgnored(_ isIgnored: Bool, issue: RepairsIssue) async -> String? {
        let error = await client.ignoreRepairsIssue(domain: issue.domain, issueId: issue.issueId, ignore: isIgnored)
        await loadRepairs()
        return error
    }

    private func loadRepairs() async {
        guard data.user?.isAdmin == true, let count = await loader?.activeRepairsCount() else {
            return
        }
        context.repairsCount = count
    }

    /// Follows the config flows in progress, which is where a discovered device waits to be set up.
    private func subscribeToDiscoveredDevices(connection: DashboardServerConnection) {
        guard context.discoveredDevicesCount == nil else {
            return
        }
        context.discoveredDevicesCount = 0
        let token = connection.subscribe(to: .configFlows) { [weak self] messages in
            guard let self else {
                return
            }
            for message in messages.arrayValue ?? [] {
                guard let flowId = message["flow_id"]?.stringValue else {
                    continue
                }
                if message["type"]?.stringValue == "removed" {
                    discoveredFlows[flowId] = nil
                } else if let flow = message["flow"].flatMap(DiscoveredFlow.init(value:)) {
                    discoveredFlows[flowId] = flow
                }
            }
            context.discoveredDevicesCount = discoveredFlows.count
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

    /// Whether what is drawn is kept as it is for now: it was saved from the last launch and the
    /// server has yet to answer in full, or the server is starting again and has only part of
    /// the home loaded.
    private var keepsWhatIsDrawn: Bool {
        dashboard != nil && (isShowingCachedData || isServerStarting)
    }

    /// The states to draw from what the server sent. While what is drawn is being kept, an
    /// entity the server has not sent (yet, if it is starting) keeps the state it was drawn
    /// with, so that nothing leaves the home only to come back.
    private func statesToDraw(from states: HACachedStates) -> HACachedStates {
        guard keepsWhatIsDrawn else {
            return states
        }
        let sent = Set(states.all.map(\.entityId))
        let kept = context.states.all.filter { !sent.contains($0.entityId) }
        guard !kept.isEmpty else {
            return states
        }
        return HACachedStates(entitiesDictionary: Dictionary(
            (Array(states.all) + kept).map { ($0.entityId, $0) },
            uniquingKeysWith: { first, _ in first }
        ))
    }

    private func apply(_ serverStates: HACachedStates) {
        self.serverStates = serverStates
        let states = statesToDraw(from: serverStates)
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

    // MARK: - What is kept for the next launch

    /// Whether what is drawn is the server's as it is now, on its way, or out of reach.
    var connectionStatus: NativeHomeConnectionStatus {
        // Nothing is said about a server that is not followed.
        guard hasStarted else {
            return .connected
        }
        if isOutOfReach || connectionPhase == .lost {
            return .disconnected
        }
        if isShowingCachedData || dashboard == nil || connectionPhase == .waiting {
            return .connecting
        }
        return .connected
    }

    /// What a dashboard is waiting for while what it draws is not the server's as it is now: the
    /// dashboard is drawn without colour until then.
    var statusMessage: String? {
        switch connectionStatus {
        case .connected: nil
        case .connecting: connectingMessage
        case .disconnected: L10n.NativeHome.Connection.disconnected(server.info.name)
        }
    }

    /// What the spinner that stands in the bar's menu says while the server is being reached.
    /// Once it is out of reach the menu is back, and a banner says so instead.
    var connectingMessage: String? {
        guard connectionStatus == .connecting else {
            return nil
        }
        return dashboard == nil ? FrontendStrings.uiPanelConfigCloudAccountConnecting : L10n.NativeHome.Cache.connecting
    }

    /// Whether there is something to put on screen: the home, saved or fresh, or word that the
    /// server is out of reach. The launch screen stays up until there is.
    var hasSomethingToShow: Bool {
        dashboard != nil || connectionStatus == .disconnected
    }

    // MARK: - The server's startup

    /// The core said what state it is in. A startup that begins is followed, step by step where
    /// the server tells; one that ends is said to have, with what failed.
    private func coreStateDidChange(to state: ServerCoreState) {
        if coreState != state {
            coreState = state
        }
        var tracker = startup
        tracker.isAdmin = data.user?.isAdmin == true
        tracker.coreStateChanged(to: state)
        update(startup: tracker)
    }

    /// Takes what the tracker now says: its notice, and the subscription it wants held.
    private func update(startup tracker: StartupProgressTracker) {
        if tracker != startup {
            startup = tracker
        }
        if tracker.subscription != heldStartupSubscription {
            heldStartupSubscription = tracker.subscription
            startupTask?.cancel()
            startupTask = tracker.subscription.map { _ in
                let messages = serverClient.bootstrapProgress()
                return Task { [weak self] in
                    // Held only while a message is taken: the stream stays open for as long as the
                    // server starts, and must not keep the pages of a server that is gone.
                    var hasAnswered = false
                    for await message in messages where !Task.isCancelled {
                        hasAnswered = true
                        self?.startupDidProgress(BootstrapProgress(value: message))
                    }
                    if !Task.isCancelled, !hasAnswered {
                        self?.startupIsNotTold()
                    }
                }
            }
        }
        scheduleStartupNoticeEnd()
    }

    /// Takes how far the server's startup has come, as it tells it.
    private func startupDidProgress(_ progress: BootstrapProgress) {
        var tracker = startup
        tracker.received(progress)
        update(startup: tracker)
        // The server's last word on its startup is that it runs: it is read again at once,
        // rather than when it next says its configuration changed.
        if progress.phase == .running, coreState != .running {
            coreStateDidChange(to: .running)
            scheduleReload(after: .zero)
        }
    }

    /// A server that tells nothing of its startup (one from before it could) has it followed by
    /// its state alone.
    private func startupIsNotTold() {
        var tracker = startup
        tracker.subscriptionRefused()
        update(startup: tracker)
    }

    /// What is said once the server has started is said for a while, then goes by itself.
    private func scheduleStartupNoticeEnd() {
        startupNoticeTask?.cancel()
        guard let duration = startup.notice?.duration, !isShowingStartupDetails else {
            return
        }
        startupNoticeTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled, let self else {
                return
            }
            var tracker = startup
            tracker.noticeDismissed()
            update(startup: tracker)
        }
    }

    private func stopFollowingStartup() {
        startupTask?.cancel()
        startupNoticeTask?.cancel()
        heldStartupSubscription = nil
        startup = StartupProgressTracker()
        coreState = .running
        isShowingStartupDetails = false
    }

    /// Reaches for the server now rather than when the connection next tries by itself.
    func reconnect() async {
        Current.api(for: server)?.connection.connect()
        await reload()
    }

    /// The connection's phase as the pages draw it, and what its coming back asks for.
    private func followConnectionPhase() {
        connectionMonitor.$phase
            .removeDuplicates()
            .sink { [weak self] phase in
                self?.connectionPhase = phase
            }
            .store(in: &observations)
        // Back after being away, however shortly: what changed meanwhile is read.
        connectionMonitor.opened
            .sink { [weak self] in
                guard let self, isFollowingServer else { return }
                hasOutdatedDashboards = true
                scheduleReload()
            }
            .store(in: &observations)
    }

    /// Draws what was saved the last time the app was open, when there is nothing drawn yet.
    private func restore() async {
        let serverId = server.identifier.rawValue
        let serverIds = Current.servers.all.map(\.identifier.rawValue)
        guard dashboard == nil else {
            return
        }
        let saved = await Task.detached(priority: .userInitiated) {
            // A server that was removed leaves nothing behind.
            NativeHomeCache.removeAll(except: serverIds)
            return NativeHomeCache.load(serverId: serverId)
        }.value
        guard let saved, dashboard == nil, !hasLoadedRegistries else {
            return
        }
        responses = saved.responses
        dashboardValues = saved.dashboards
        data.applyServer(saved.responses)
        applyRegistries(saved.responses)
        userDashboards = saved.dashboards.compactMapValues { value in
            userDashboard(from: value)
        }
        mapDashboards = Set(saved.dashboards.filter { Self.isMap($0.value) }.keys)
        context.states.update(HACachedStates(entitiesDictionary: Dictionary(
            saved.entities.map { ($0.entityId, $0) },
            uniquingKeysWith: { first, _ in first }
        )))
        lastEntityCount = saved.entities.count
        iconsMap = Current.entityComponentIcons().iconsMap(for: serverId) ?? iconsMap
        hasLoadedRegistries = true
        isShowingCachedData = true
        regenerate()
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: Self.saveDelay)
            guard !Task.isCancelled else {
                return
            }
            self?.save()
        }
    }

    /// Saves what is drawn for the next launch. Nothing is saved of what was itself read from the
    /// file and has not been confirmed by the server since.
    private func save() {
        guard NativeHomeState.shared.isEnabled, hasLoadedRegistries, !isShowingCachedData else {
            return
        }
        saveTask?.cancel()
        let cache = NativeHomeCache(
            responses: responses,
            dashboards: dashboardValues,
            entities: Array(context.states.all)
        )
        let serverId = server.identifier.rawValue
        Task.detached(priority: .utility) {
            cache.save(serverId: serverId)
        }
    }

    // MARK: - The home dashboard

    private func regenerate() {
        generator.regenerate(
            context: context,
            data: data,
            fallbackLanguage: Bundle.main.preferredLocalizations.first ?? Self.defaultLanguage
        )
        dashboard = generator.home
        draw(in: context.appThemePalette(settings: data.themeSettings, isRecoveryMode: data.isRecoveryMode))
        let scheme = context.appColorScheme(settings: data.themeSettings, isRecoveryMode: data.isRecoveryMode)
        if scheme != themeColorScheme {
            themeColorScheme = scheme
        }
        router.dashboardDidChange()
    }

    /// Draws the native home in a theme, `nil` for the frontend's defaults.
    func draw(in palette: HAThemePalette?) {
        guard palette != themePalette else { return }
        // Set where colours read it before the views that draw them are rebuilt.
        HAThemeStore.current = palette
        themePalette = palette
    }

    /// A view of the dashboard with its content generated, or `nil` when it has no such view.
    func view(atPath viewPath: String) -> HADashboardView? {
        generator.view(atPath: viewPath, context: context, data: data)
    }

    /// Whether a path is one of the summary panels (lights, climate, security, maintenance) of a server that
    /// has them, which the native home draws as views of its own.
    private func isSummaryPanel(_ viewPath: String) -> Bool {
        generator.isSummaryPanel(viewPath, context: context)
    }

    /// The title of a view that has none of its own.
    func title(forViewPath viewPath: String) -> String? {
        switch HomeSummary(rawValue: viewPath) {
        case .light: return FrontendStrings.uiPanelLovelaceStrategyLightLights
        case .climate: return FrontendStrings.panelClimate
        case .security: return FrontendStrings.panelSecurity
        case .maintenance: return FrontendStrings.panelMaintenance
        default: return nil
        }
    }

    /// Whether the server's pages are known, from the server or from last time: which of them are
    /// dashboards, and so which the app draws.
    var knowsThePages: Bool {
        hasLoadedRegistries
    }

    /// The view the dashboard opens on.
    var rootView: HADashboardView? {
        dashboard?.views.first.flatMap { view(atPath: $0.id) }
    }

    // MARK: - The user's own dashboards

    /// The name the server gives a dashboard, for one whose configuration has no title.
    func dashboardTitle(urlPath: String) -> String? {
        data.dashboardTitles[urlPath]
    }

    /// One of the user's dashboards as the app draws it, from its configuration: written out card
    /// by card, or generated by a strategy the app has a port of (a "Webpage" dashboard is one).
    /// `nil` for one that is generated some other way.
    private func userDashboard(from value: HADashboardValue) -> HADashboard? {
        generator.userDashboard(from: value, context: context)
    }

    /// Reads one of the user's dashboards, again if it was read before.
    ///
    /// A dashboard already being read is not read twice: the caller waits for that read instead.
    func loadDashboard(urlPath: String) async {
        guard let loader else {
            awaitedDashboards.insert(urlPath)
            return
        }
        if let load = dashboardLoads[urlPath] {
            await load.value
            return
        }
        awaitedDashboards.remove(urlPath)
        let load = Task { [weak self] in
            guard let self else {
                return
            }
            await readDashboard(urlPath: urlPath, loader: loader)
            // Before whoever waits for this read goes on, so that none takes it for a newer one.
            dashboardLoads[urlPath] = nil
        }
        dashboardLoads[urlPath] = load
        await load.value
    }

    /// Reads one of the user's dashboards after a change to it. A read already under way may have
    /// been answered from before the change: it is waited for, and the dashboard read once more.
    func rereadDashboard(urlPath: String) async {
        await dashboardLoads[urlPath]?.value
        await loadDashboard(urlPath: urlPath)
    }

    private func readDashboard(urlPath: String, loader: DashboardLoader) async {
        let value = await loader.dashboardConfiguration(urlPath: urlPath)
        // No answer while the server is still being reached says nothing about the dashboard: what
        // it was last time stays.
        guard value != nil || !isShowingCachedData else {
            return
        }
        // Nor does one because the connection was lost: it is asked for again once that is back.
        guard value != nil || isConnected else {
            awaitedDashboards.insert(urlPath)
            return
        }
        let isMap = Self.isMap(value)
        if isMap != mapDashboards.contains(urlPath) {
            if isMap {
                mapDashboards.insert(urlPath)
            } else {
                mapDashboards.remove(urlPath)
            }
        }
        if isMap, let value {
            // The map is drawn as a page of its own, and kept for the next launch like the others.
            userDashboards[urlPath] = nil
            answeredDashboards.insert(urlPath)
            if dashboardValues[urlPath] != value {
                dashboardValues[urlPath] = value
                scheduleSave()
            }
            return
        }
        // No configuration is a dashboard the frontend generates on its own; a strategy is one it
        // generates from a recipe, which only some have a port here.
        guard let value, let dashboard = userDashboard(from: value) else {
            userDashboards[urlPath] = nil
            dashboardValues[urlPath] = nil
            answeredDashboards.insert(urlPath)
            return
        }
        answeredDashboards.insert(urlPath)
        if userDashboards[urlPath] != dashboard {
            userDashboards[urlPath] = dashboard
        }
        if dashboardValues[urlPath] != value {
            dashboardValues[urlPath] = value
            scheduleSave()
        }
    }

    private var isConnected: Bool {
        guard case .ready = Current.api(for: server)?.connection.state else {
            return false
        }
        return true
    }

    /// Whether a dashboard is one this user may edit: one kept in a file is edited in the file.
    func canEditDashboard(urlPath: String) -> Bool {
        context.hass.user?.isAdmin == true && dashboardModes[urlPath] == "storage"
    }

    // MARK: - What the dashboards' menu offers

    /// Search has no native version yet, which is said.
    func showSearch() {
        router.closeAreaSheet()
        router.isShowingSearch = true
    }

    /// Shows the server's notifications, over the dashboard.
    ///
    /// - Parameter sourceID: the bell that was tapped, as a transition source, for the
    ///   notifications to grow out of. `nil` when they were asked for some other way.
    func showNotifications(from sourceID: String? = nil) {
        router.closeAreaSheet()
        router.notificationsSourceID = sourceID
        router.isShowingNotifications = true
    }

    /// Dismisses one of the server's notifications. It leaves the list when the server says so.
    func dismiss(_ notification: NativeHomeNotification) {
        client.perform(HADashboardServiceCall(
            domain: NativeHomeNotificationAction.domain,
            service: NativeHomeNotificationAction.dismiss.rawValue,
            data: ["notification_id": .string(notification.id)]
        ))
    }

    /// Dismisses every notification of the server.
    func dismissAllNotifications() {
        client.perform(HADashboardServiceCall(
            domain: NativeHomeNotificationAction.domain,
            service: NativeHomeNotificationAction.dismissAll.rawValue
        ))
    }

    /// Whether the server has Assist to open.
    var hasAssist: Bool {
        context.hass.components.contains(ServerComponent.conversation.rawValue)
    }

    /// Shows Assist, which is a screen of the app's own.
    ///
    /// - Parameter server: the server to talk to, when it is not the one whose pages are shown.
    func showAssist(pipelineId: String = "", startsListening: Bool = false, server: Server? = nil) {
        router.closeAreaSheet()
        router.moreInfo = nil
        router.isShowingNotifications = false
        router.assist = NativeHomeAssistRequest(
            pipelineId: pipelineId,
            startsListening: startsListening,
            serverIdentifier: server?.identifier
        )
    }

    /// What the "Edit" entry is for a view of the home dashboard, when the user may edit it: the
    /// overview and each area can be edited, the other views cannot.
    func editTitle(forViewPath viewPath: String) -> String? {
        guard context.hass.user?.isAdmin == true else {
            return nil
        }
        if viewPath == NativeHomePath.overview || viewPath == dashboard?.views.first?.id {
            return FrontendStrings.uiPanelLovelaceMenuEditOverview
        }
        if viewPath == FrontendSystemDataKey.security.rawValue {
            return FrontendStrings.uiPanelSecurityEditorTitle
        }
        return NativeHomePath.areaId(forViewPath: viewPath) != nil ? FrontendStrings.uiPanelLovelaceMenuEditArea : nil
    }

    /// Opens the editor of a view of the home dashboard: the home's own for its overview, the
    /// security summary's for its page, and an area's for its view.
    func edit(viewPath: String) {
        if viewPath == NativeHomePath.overview || viewPath == dashboard?.views.first?.id {
            router.isEditingHome = true
        } else if viewPath == FrontendSystemDataKey.security.rawValue {
            router.isEditingSecurity = true
        } else if let areaId = NativeHomePath.areaId(forViewPath: viewPath),
                  context.hass.areas.contains(where: { $0.areaId == areaId }) {
            router.editedArea = NativeHomeEditedArea(id: areaId)
        }
    }

    /// Says that the server took what an editor changed, as the frontend does.
    func sayItIsSaved() {
        if #available(iOS 18, *) {
            ToastPresenter.shared.show(
                id: "native-home-saved",
                symbol: .checkmarkCircleFill,
                symbolForegroundStyle: (.white, .green),
                title: FrontendStrings.uiCommonSuccessfullySaved,
                duration: 3
            )
        }
    }

    // MARK: - Adding an entity to what the app offers

    /// What the app can add an entity to: its widgets, the watch, the car screen, a link.
    private func addToActions(for entityId: String) async -> [DashboardAddToAction] {
        await withCheckedContinuation { continuation in
            addToHandler.actionsForEntity(entityId: entityId).done { actions in
                continuation.resume(returning: actions.map { action in
                    DashboardAddToAction(
                        id: action.actionType,
                        name: action.text(),
                        details: action.details(),
                        icon: action.mdiIcon,
                        isEnabled: action.enabled
                    )
                })
            }.catch { error in
                Current.Log.error("Native home: reading what \(entityId) can be added to failed: \(error)")
                continuation.resume(returning: [])
            }
        }
    }

    private func performAddToAction(_ action: DashboardAddToAction, entityId: String) {
        addToHandler.actionsForEntity(entityId: entityId).then { [addToHandler] actions -> Promise<Void> in
            guard let chosen = actions.first(where: { $0.actionType == action.id }) else {
                return .value(())
            }
            return addToHandler.execute(action: chosen, entityId: entityId)
        }.catch { [weak self] error in
            Current.Log.error("Native home: adding \(entityId) to \(action.id) failed: \(error)")
            self?.router.present(unsupported: error.localizedDescription)
        }
    }

    // MARK: - Acting on a tap

    /// Hands what a card asked for to whoever carries it out: the router for what moves or
    /// presents, the server for what acts. What has no native version yet is said.
    private func handle(_ request: DashboardActionRequest) {
        Current.Log.verbose("Native home: \(request)")
        switch request {
        case let .navigate(navigationPath, origin):
            router.navigate(to: navigationPath, from: origin)
        case let .moreInfo(entityId):
            let entity = context.states.entity(entityId)
            if let entity, entity.domain == Domain.camera.rawValue {
                // A camera's details are what it shows, in the app's own player over the whole
                // screen, out of the card that was tapped.
                router.presentCamera(entityId: entityId)
            } else if DashboardMoreInfoView.isNative(entity) {
                router.presentMoreInfo(entityId: entityId)
            } else if entity == nil {
                router.present(unsupported: FrontendStrings.uiCardCommonEntityNotFound)
            } else {
                router.present(unsupported: L10n.NativeHome.Unsupported.details(
                    context.entityName(entityId)
                ))
            }
        case let .toggle(entityId):
            client.toggle(entityId: entityId, state: context.states.state(entityId) ?? "")
        case let .performAction(call):
            client.perform(call)
        case let .openURL(urlString):
            if urlString.hasPrefix("/") {
                router.openPage(urlString)
            } else if let url = URL(string: urlString) {
                UIApplication.shared.open(url)
            }
        case .assist:
            showAssist()
        case let .homePanel(event):
            switch event["home_panel"]?["type"]?.stringValue {
            case "add_integration":
                router.openPage("/config/integrations/dashboard/add")
            case "assign_area":
                if let deviceId = event["home_panel"]?["device_id"]?.stringValue {
                    router.openPage("/config/devices/device/\(deviceId)")
                }
            default:
                // An event for a custom card or an integration's own frontend code.
                router.present(unsupported: L10n.NativeHome.Unsupported.action("fire-dom-event"))
            }
        case let .confirm(request):
            router.confirmation = request
        case let .unsupported(action):
            router.present(unsupported: L10n.NativeHome.Unsupported.action(action))
        case let .unsupportedFeature(type):
            router.present(unsupported: L10n.NativeHome.Unsupported.cardFeature(type))
        case let .unavailable(feature):
            router.present(unavailable: feature.name)
        }
    }
}

// MARK: - What the router asks

extension NativeHomeViewModel: NativeHomeRouterDataSource {
    var hasDashboard: Bool {
        dashboard != nil
    }

    var isAdmin: Bool {
        context.hass.user?.isAdmin == true
    }

    var overviewViewId: String? {
        dashboard?.views.first?.id
    }

    func hasView(atPath viewPath: String) -> Bool {
        isSummaryPanel(viewPath) || dashboard?.view(atPath: viewPath) != nil
    }

    /// Where an address is, when that is a dashboard the app may be able to draw.
    func location(forAddress address: String?) -> NativeDashboardLocation? {
        guard let address else {
            return nil
        }
        if let viewPath = NativeHomePath.viewPath(forAddress: address) {
            return .home(viewPath: viewPath)
        }
        // What follows the page's address says what is on it, not which page it is.
        let page = address.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? address
        let components = page.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard let urlPath = components.first else {
            return nil
        }
        if dashboardModes[urlPath] != nil {
            if mapDashboards.contains(urlPath) {
                return .map
            }
            return .dashboard(urlPath: urlPath, viewPath: components.count > 1 ? components[1] : nil)
        }
        // A built-in page the app draws, when the server has it.
        if let panel = NativeHomePanel(rawValue: urlPath), context.hass.panels.contains(urlPath) {
            return panel.location
        }
        if let panel = HistoryPanel(rawValue: urlPath), context.hass.panels.contains(urlPath) {
            switch panel {
            case .history: return .history
            case .logbook: return .logbook
            }
        }
        // A site in the sidebar or an add-on's interface, by its panel or named outright.
        if let panel = webPanels[urlPath] ?? DashboardWebPanel(address: address) {
            return .web(panel)
        }
        return nil
    }

    /// Whether a dashboard's configuration is the map's, generated by the frontend's map strategy.
    nonisolated static func isMap(_ configuration: HADashboardValue?) -> Bool {
        NativeHomeDashboardStrategy(configuration: configuration) == .map
    }

    /// What the energy dashboard is set up to read.
    var energyPreferences: EnergyDashboardPreferences {
        data.energy
    }

    /// The currency the server counts costs in.
    var currency: String? {
        data.currency
    }

    /// How much a set of statistics grew over a stretch, part by part.
    func energyChanges(of statisticIds: [String], in interval: DateInterval, period: EnergyPeriod) async
        -> EnergyChanges? {
        await client.energyChanges(of: statisticIds, in: interval, period: period.statisticsPeriod)
    }

    /// What a set of statistics are called and measured in.
    /// How much a set of statistics grew over a stretch, by the period the frontend picks for it.
    func energyChanges(of statisticIds: [String], in range: EnergyDateRange, period: EnergyStatisticsPeriod) async
        -> EnergyChanges? {
        await client.energyChanges(
            of: statisticIds,
            in: DateInterval(start: range.start, end: max(range.end, range.start)),
            period: period.rawValue
        )
    }

    /// The cost sensors core keeps for priced energy sources.
    func energyInfo() async -> HADashboardRuntimeKit.EnergyInfo {
        await HADashboardRuntimeKit.EnergyInfo(costSensors: client.energyCostSensors())
    }

    func statisticsMetadata(of statisticIds: [String]) async -> [String: (name: String?, unit: String?)] {
        await client.statisticsMetadata(of: statisticIds)
    }

    /// The states a set of entities went through over a stretch, by entity. `nil` when the server
    /// could not be asked.
    func history(of entityIds: [String], in interval: DateInterval) async -> [String: [DashboardHistoryPoint]]? {
        await client.stateHistory(of: entityIds, in: interval)
    }

    /// What happened over a stretch, newest first: to a set of entities, or anywhere when it is
    /// empty. `nil` when the server could not be asked.
    func logbook(of entityIds: [String], in interval: DateInterval) async -> [HADashboardValue]? {
        await client.logbook(of: entityIds, in: interval)
    }

    /// The web view that shows a page which stays a web page: a site a card or a panel frames, or
    /// the interface of an add-on. A link it opens in a window of its own goes to the browser.
    func webFrame(for source: NativeHomeWebSource) -> NativeHomeWebFrame {
        NativeHomeWebFrame(server: server, source: source) { url in
            UIApplication.shared.open(url)
        }
    }

    /// The view of one of the user's dashboards at an address, when it has been read and is one
    /// the native renderer draws.
    func userView(urlPath: String, viewPath: String?) -> HADashboardView? {
        guard let dashboard = userDashboards[urlPath] else {
            return nil
        }
        let view = viewPath.map(dashboard.view(atPath:)) ?? dashboard.views.first
        return view.flatMap { $0.isNativelyDrawable ? $0 : nil }
    }

    /// The view a page of one of the user's dashboards shows: the one at its address or, when the
    /// dashboard no longer has it (it was renamed or deleted), the first, as the frontend does.
    func shownView(urlPath: String, viewPath: String?) -> HADashboardView? {
        if let view = userView(urlPath: urlPath, viewPath: viewPath) {
            return view
        }
        guard let viewPath, let dashboard = userDashboards[urlPath], dashboard.view(atPath: viewPath) == nil else {
            return nil
        }
        return dashboard.views.first(where: \.isNativelyDrawable)
    }

    /// Whether one of the user's dashboards has been read and has no views: a new one, or one whose
    /// last view was deleted.
    func hasNoViews(urlPath: String) -> Bool {
        userDashboards[urlPath]?.views.isEmpty == true
    }

    func isDashboardLoaded(urlPath: String) -> Bool {
        userDashboards[urlPath] != nil
    }
}
