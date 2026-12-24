import Combine
import Foundation
import HAKit
import Shared
import WatchKit

/// The home dashboard of one server on the watch: what it is made of comes from the phone
/// (`WatchHomeDashboardStore`), and the states straight from the server, asked for while a page is shown.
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

    private static let refreshInterval: TimeInterval = 15
    /// How old the states can get before they are said to be.
    private static let staleInterval: TimeInterval = 30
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
    /// Whether the server hasn't answered in a while, or not at all.
    @Published private(set) var isStale = false
    /// Opens what a tap leads to. Set by the page on screen.
    var open: ((Request) -> Void)?

    private let icons = DashboardComponentIcons()
    private let generator = DashboardGenerator(strings: .app)
    private var data = DashboardServerData()
    private var contents: Data?
    /// The entities the server has, `nil` until it answered.
    private var entityIds: Set<String>?
    private var latestLoad = 0
    private var latestRefresh = 0
    private var lastUpdate: Date?
    private var startedAt = Current.date()
    private var pagesOnScreen = 0
    private var timer: Timer?

    init(serverId: String) {
        self.serverId = serverId
        self.context = DashboardContext(strings: .app, describer: .app(icons: icons))
        context.perform = { [weak self] in self?.handle($0) }
        // Whether the server was starting is only known from when the phone last asked. What it has shows
        // in its states.
        generator.drawsHomeWhileStarting = true
    }

    private var server: Server? {
        Current.servers.all.first { $0.identifier.rawValue == serverId }
    }

    // MARK: - What the home is made of

    /// Reads what the phone last sent, when it is any different from what is shown.
    func load() async {
        latestLoad += 1
        let load = latestLoad
        let serverId = serverId
        let shown = contents
        let (contents, answers) = await Task.detached(priority: .userInitiated) {
            let contents = WatchHomeDashboardStore.load(serverId: serverId)
            // Reading what they say takes far longer than comparing them.
            return (contents, contents == shown ? nil : contents.flatMap(DashboardCacheContents.init(data:)))
        }.value
        // A later load read the same or something newer.
        guard load == latestLoad, let answers else { return }
        self.contents = contents
        icons.map = WatchHomeDashboardIcons.icons(in: answers.responses)
        data.applyServer(answers.responses)
        data.applyRegistries(answers.responses)
        regenerate()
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

    /// Follows the states for as long as a page is on screen.
    func pageDidAppear() {
        pagesOnScreen += 1
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: Self.refreshInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateStaleness()
                self?.refresh()
            }
        }
        retry()
    }

    func pageDidDisappear() {
        pagesOnScreen = max(0, pagesOnScreen - 1)
        guard pagesOnScreen == 0 else { return }
        timer?.invalidate()
        timer = nil
    }

    /// Reads the states now, giving the server the time it had at first to answer.
    func retry() {
        startedAt = Current.date()
        lastUpdate = nil
        isStale = false
        refresh()
    }

    private func refresh() {
        guard let server else { return }
        latestRefresh += 1
        let refresh = latestRefresh
        WatchEntityStateFetcher.fetchStates(server: server) { [weak self] data in
            Task { [weak self] in
                // A large home has thousands of them.
                let entities = await Task.detached(priority: .userInitiated) {
                    data.flatMap { try? WatchEntityStateFetcher.entities(from: $0) }
                }.value
                // A later refresh has the newer states.
                guard let self, refresh == latestRefresh else { return }
                if let entities {
                    lastUpdate = Current.date()
                    isStale = false
                    apply(entities)
                } else if entityIds == nil {
                    // There is nothing to show meanwhile.
                    isStale = true
                } else {
                    updateStaleness()
                }
            }
        }
    }

    /// Evaluated with every refresh too: an answer that never comes is no failure to go by.
    private func updateStaleness() {
        let isStale = Current.date().timeIntervalSince(lastUpdate ?? startedAt) >= Self.staleInterval
        guard isStale != self.isStale else { return }
        self.isStale = isStale
    }

    func apply(_ entities: [HAEntity]) {
        context.states.update(HACachedStates(entitiesDictionary: Dictionary(
            entities.map { ($0.entityId, $0) },
            uniquingKeysWith: { first, _ in first }
        )))
        // Which entities there are decides what the home lists; the state they are in does not.
        let entityIds = Set(entities.map(\.entityId))
        if entityIds != self.entityIds {
            self.entityIds = entityIds
            regenerate()
        }
    }

    private func refresh(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            // The page may be gone by then, and the next one reads them anyway.
            guard let self, pagesOnScreen > 0 else { return }
            refresh()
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
                refresh(after: Self.actionDelay)
            } else {
                WKInterfaceDevice.current().play(.failure)
                open?(.message(L10n.Watch.Home.Dashboard.actionFailed))
            }
        }
    }
}
