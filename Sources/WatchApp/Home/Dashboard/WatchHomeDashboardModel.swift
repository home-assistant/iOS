import Combine
import Foundation
import HAKit
import Shared
import WatchKit

/// The home dashboard of one server on the watch: what it is made of comes from the phone
/// (`WatchHomeDashboardStore`), and the states straight from the server.
///
/// The entities on screen are each polled like everywhere else on the watch
/// (`WatchHomeDashboardEntityPollers`). All of the states, which take long to get in a large home, are only
/// read for which entities there are to list. What counts across them is asked of the iPhone as often as an
/// entity on screen is, for the entities a summary on screen counts alone, and goes by all of the states
/// where the iPhone can't answer.
@MainActor
final class WatchHomeDashboardModel: ObservableObject {
    /// What a tap needs the screen for.
    enum Request {
        case page(String)
        case details(entityId: String)
        case assist
        case confirmation(DashboardConfirmationRequest)
        case message(String)
    }

    /// How often all of the states are read.
    private static let refreshInterval: TimeInterval = 60
    /// The same after it failed, and until it worked once.
    private static let retryInterval: TimeInterval = 15
    /// How long an answer is waited for before another is asked for.
    private static let abandonInterval: TimeInterval = 30
    /// How old they can get before that is said of what goes by them.
    private static let staleInterval: TimeInterval = 90
    /// How long the server has to answer once a page is opened, before anything is said of it.
    private static let answerTimeout: TimeInterval = 30
    /// How long the states saved for the next launch are kept before they are saved again.
    private static let savedStatesInterval: TimeInterval = 600
    /// How long after an action the states are read again, for the server to have carried it out.
    private static let actionDelay: TimeInterval = 1
    private static let defaultLanguage = "en"
    private static var models: [String: WatchHomeDashboardModel] = [:]

    /// The model of a server's home, one for all of its pages.
    static func model(serverId: String) -> WatchHomeDashboardModel {
        if let model = models[serverId] {
            return model
        }
        let model = WatchHomeDashboardModel(serverId: serverId)
        models[serverId] = model
        return model
    }

    let serverId: String
    let context: DashboardContext
    /// Changes when the pages were generated again.
    @Published private(set) var version = 0
    @Published private(set) var isReady = false
    /// Whether there is nothing to show because the server doesn't answer.
    @Published private(set) var isUnreachable = false
    /// Whether what is shown was saved the last time, with the server still to answer.
    @Published private(set) var isShowingSavedStates = false
    /// Opens what a tap leads to. Set by the page on screen.
    var open: ((Request) -> Void)?
    let entityPollers: WatchHomeDashboardEntityPollers

    private let icons = DashboardComponentIcons()
    private let generator = DashboardGenerator(strings: .app)
    private var data = DashboardServerData()
    private var contents: Data?
    /// The entities the server has, `nil` until it answered.
    private var entityIds: Set<String>?
    private var latestLoad = 0
    private var allStates = WatchRefreshPacer(
        interval: WatchHomeDashboardModel.refreshInterval,
        retryInterval: WatchHomeDashboardModel.retryInterval,
        abandonInterval: WatchHomeDashboardModel.abandonInterval
    )
    private var summaryStates = WatchRefreshPacer(
        interval: WatchStatePolling.interval,
        retryInterval: WatchStatePolling.interval,
        abandonInterval: WatchHomeDashboardModel.abandonInterval
    )
    private var lastUpdate: Date?
    private var lastSavedStatesAt: Date?
    private var hasFailed = false
    private var startedAt = Current.date()
    private var pagesOnScreen = 0
    private var summariesOnScreen = WatchSummariesOnScreen()
    private var isSummaryRefreshScheduled = false
    private var timer: Timer?

    init(serverId: String) {
        self.serverId = serverId
        self.context = DashboardContext(strings: .app, describer: .app(icons: icons))
        self.entityPollers = WatchHomeDashboardEntityPollers(serverId: serverId, states: context.states)
        entityPollers.onAnswer = { [weak self] in self?.serverDidAnswer() }
        context.perform = { [weak self] in self?.handle($0) }
        // Whether the server was starting is only known from when the phone last asked. What it has shows
        // in its states.
        generator.drawsHomeWhileStarting = true
    }

    private var server: Server? {
        Current.servers.all.first { $0.identifier.rawValue == serverId }
    }

    // MARK: - What the home is made of

    /// Reads what the phone last sent, when it is any different from what is shown, and the states saved
    /// the last time until the server has answered with its own.
    func load() async {
        latestLoad += 1
        let load = latestLoad
        let serverId = serverId
        let shown = contents
        let needsSavedStates = entityIds == nil
        let (contents, answers, saved) = await Task.detached(priority: .userInitiated) {
            let contents = WatchHomeDashboardStore.load(serverId: serverId)
            // Reading what they say takes far longer than comparing them.
            let answers = contents == shown ? nil : contents.flatMap(DashboardCacheContents.init(data:))
            let states = needsSavedStates ? WatchHomeStatesCache.load(serverId: serverId) : nil
            let saved = states.flatMap { try? WatchEntityStateFetcher.entities(from: $0) }
            return (contents, answers, saved)
        }.value
        // A later load read the same or something newer.
        guard load == latestLoad else { return }
        if let answers {
            self.contents = contents
            icons.map = WatchHomeDashboardIcons.icons(in: answers.responses)
            data.applyWatchHome(answers.responses)
        }
        if entityIds == nil, let saved, !saved.isEmpty {
            isShowingSavedStates = true
            apply(saved)
        } else if answers != nil {
            regenerate()
        }
    }

    private func regenerate() {
        guard contents != nil, entityIds != nil else { return }
        generator.regenerate(
            context: context,
            data: data,
            fallbackLanguage: Bundle.main.preferredLocalizations.first ?? Self.defaultLanguage
        )
        isReady = true
        version += 1
    }

    /// A page of the home, or `nil` when there is none at that path.
    func view(atPath viewPath: String) -> HADashboardView? {
        let path = viewPath == NativeHomePath.overview ? generator.home?.views.first?.id : viewPath
        return path.flatMap { generator.view(atPath: $0, context: context, data: data) }
    }

    func title(ofPage viewPath: String) -> String {
        if let title = view(atPath: viewPath)?.title, !title.isEmpty {
            return title
        }
        return HomeSummary(rawValue: viewPath).map { context.strings.home.label(for: $0) }
            ?? L10n.Watch.Home.Dashboard.title
    }

    func iconName(ofEntity entityId: String) -> String {
        context.states.entity(entityId)?.getMDI(componentIcons: icons.map).name ?? ""
    }

    /// Whether the home has a page where a card leads to.
    func canOpen(_ navigationPath: String) -> Bool {
        guard let viewPath = NativeHomePath.viewPath(forNavigationPath: navigationPath) else { return false }
        return view(atPath: viewPath)?.hasContentOnWatch == true
    }

    // MARK: - States

    /// Reads the states now and then for as long as a page is on screen.
    func pageDidAppear() {
        pagesOnScreen += 1
        refreshSummaryStates(isForced: true)
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: WatchStatePolling.interval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refreshIfNeeded() }
        }
        startedAt = Current.date()
        hasFailed = false
        refreshIfNeeded()
    }

    func pageDidDisappear() {
        pagesOnScreen = max(0, pagesOnScreen - 1)
        guard pagesOnScreen == 0 else { return }
        timer?.invalidate()
        timer = nil
    }

    func summaryDidAppear(_ card: HADashboardHomeSummaryCard) {
        summariesOnScreen.start(card)
        guard !isSummaryRefreshScheduled else { return }
        isSummaryRefreshScheduled = true
        Task { [weak self] in
            self?.isSummaryRefreshScheduled = false
            self?.refreshSummaryStates(isForced: true)
        }
    }

    func summaryDidDisappear(_ card: HADashboardHomeSummaryCard) {
        summariesOnScreen.stop(card)
    }

    /// Reads the states now, giving the server the time it had at first to answer.
    func retry() {
        startedAt = Current.date()
        hasFailed = false
        updateStaleness()
        refreshAllStates(isForced: true)
        refreshSummaryStates(isForced: true)
    }

    private func refreshIfNeeded() {
        updateStaleness()
        refreshAllStates(isForced: false)
        refreshSummaryStates(isForced: false)
    }

    /// Evaluated with every refresh too: an answer that never comes is no failure to go by.
    private func updateStaleness() {
        let now = Current.date()
        let isWaiting = !hasFailed && now.timeIntervalSince(startedAt) < Self.answerTimeout
        let isUnreachable = entityIds == nil && !isWaiting
        if self.isUnreachable != isUnreachable {
            self.isUnreachable = isUnreachable
        }
        let isOld = lastUpdate.map { now.timeIntervalSince($0) >= Self.staleInterval } ?? isShowingSavedStates
        let isStale = isOld && !isWaiting
        if context.states.isStale != isStale {
            context.states.isStale = isStale
        }
    }

    private func refreshAllStates(isForced: Bool) {
        guard let server, let request = allStates.begin(at: Current.date(), isForced: isForced) else { return }
        WatchEntityStateFetcher.fetchStates(server: server) { [weak self] data in
            Task { [weak self] in
                // A large home has thousands of them.
                let entities = await Task.detached(priority: .userInitiated) {
                    data.flatMap { try? WatchEntityStateFetcher.entities(from: $0) }
                }.value
                guard let self else { return }
                let now = Current.date()
                if allStates.finish(request, succeeded: entities != nil, at: now), let entities {
                    hasFailed = false
                    lastUpdate = now
                    apply(entities)
                    serverDidAnswer()
                    if let data {
                        keepForNextLaunch(data, at: now)
                    }
                } else if entities == nil {
                    hasFailed = allStates.hasFailed
                }
                updateStaleness()
            }
        }
    }

    /// Asks the iPhone for the states the summaries on screen count. With none on screen it asks for none.
    private func refreshSummaryStates(isForced: Bool) {
        guard let server, entityIds != nil else { return }
        let counted = summaryEntityIds()
        guard !counted.isEmpty,
              let request = summaryStates.begin(at: Current.date(), isForced: isForced) else { return }
        WatchEntityStateFetcher.fetchStateDigests(of: counted, server: server) { [weak self] digests in
            guard let self else { return }
            let now = Current.date()
            guard summaryStates.finish(request, succeeded: digests != nil, at: now), let digests else { return }
            let isComplete = counted.allSatisfy { digests[$0] != nil || self.context.states.entity($0) == nil }
            if isComplete {
                lastUpdate = now
            }
            serverDidAnswer()
            for (entityId, digest) in digests {
                if let entity = context.states.entity(entityId)?.applying(digest) {
                    context.states.update(entity)
                }
            }
            updateStaleness()
        }
    }

    private func serverDidAnswer() {
        guard isShowingSavedStates else { return }
        isShowingSavedStates = false
    }

    private func keepForNextLaunch(_ states: Data, at now: Date) {
        if let lastSavedStatesAt, now.timeIntervalSince(lastSavedStatesAt) < Self.savedStatesInterval {
            return
        }
        lastSavedStatesAt = now
        let serverId = serverId
        Task.detached(priority: .utility) {
            do {
                try WatchHomeStatesCache.save(states, serverId: serverId)
            } catch {
                Current.Log.error("The states of the home could not be saved for the next launch: \(error)")
            }
        }
    }

    private func summaryEntityIds() -> [String] {
        guard pagesOnScreen > 0, !summariesOnScreen.cards.isEmpty else { return [] }
        let states = context.states.snapshot
        return context.summaries.entityIds(readBy: summariesOnScreen.cards) { states[$0]?.state }.sorted()
    }

    func apply(_ entities: [HAEntity]) {
        context.states.update(HACachedStates(entitiesDictionary: Dictionary(
            entities.map { entity in
                // The entities on screen are asked for more often, so what is known can be the newer.
                let known = context.states.entity(entity.entityId)
                return (entity.entityId, known.map { $0.lastUpdated > entity.lastUpdated ? $0 : entity } ?? entity)
            },
            uniquingKeysWith: { first, _ in first }
        )))
        // Which entities there are decides what the home lists; the state they are in does not.
        let entityIds = Set(entities.map(\.entityId))
        if entityIds != self.entityIds {
            self.entityIds = entityIds
            regenerate()
        }
    }

    // MARK: - Acting on a tap

    private func handle(_ request: DashboardActionRequest) {
        switch request {
        case let .navigate(path, _):
            if canOpen(path), let viewPath = NativeHomePath.viewPath(forNavigationPath: path) {
                open?(.page(viewPath))
            } else {
                open?(.message(L10n.Watch.Home.Dashboard.unavailable))
            }
        case let .moreInfo(entityId):
            open?(.details(entityId: entityId))
        case let .toggle(entityId):
            toggle(entityId)
        case let .performAction(call):
            var payload = call.data?.anyValue as? [String: Any] ?? [:]
            payload.merge(call.target?.anyValue as? [String: Any] ?? [:]) { _, target in target }
            send(domain: call.domain, service: call.service, payload: payload)
        case .assist:
            open?(.assist)
        case let .confirm(request):
            open?(.confirmation(request))
        case .openURL, .homePanel, .unsupported, .unsupportedFeature, .unavailable:
            open?(.message(L10n.Watch.Home.Dashboard.unavailable))
        }
    }

    /// Does what the entity is for: turns it on or off, opens it, runs it.
    func toggle(_ entityId: String) {
        let state = context.states.state(entityId) ?? ""
        guard let domain = Domain(entityId: entityId),
              let service = domain.mainAction(state: state) ?? domain.toggleService(state: state) else {
            open?(.message(L10n.Watch.Home.Dashboard.unavailable))
            return
        }
        send(domain: domain.serviceDomain, service: service.rawValue, payload: ["entity_id": entityId])
    }

    private func send(domain: String, service: String, payload: [String: Any]) {
        guard let server else { return }
        WKInterfaceDevice.current().play(.click)
        WatchServiceCallSender.send(
            domain: domain,
            service: service,
            payload: payload,
            server: server
        ) { [weak self] succeeded in
            guard let self else { return }
            if succeeded {
                entityPollers.refresh(after: Self.actionDelay)
                Task { [weak self] in
                    try? await Task.sleep(nanoseconds: UInt64(Self.actionDelay * 1_000_000_000))
                    self?.refreshSummaryStates(isForced: true)
                }
            } else {
                WKInterfaceDevice.current().play(.failure)
                open?(.message(L10n.Watch.Home.Dashboard.actionFailed))
            }
        }
    }
}
