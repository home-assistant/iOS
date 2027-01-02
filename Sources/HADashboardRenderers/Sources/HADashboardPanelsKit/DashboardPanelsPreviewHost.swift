import HADashboardUIKit
import SwiftUI

/// A host with no server behind it, for previews, tests and the demo app: the states, history,
/// activity, energy statistics, issues and discovered devices of ``DashboardPanelsPreviewFixtures``.
/// What a page would present is only recorded, and what it would change on the server is not.
///
/// What it answers with can be changed for a page that should draw an empty or failed state.
@MainActor
public final class DashboardPanelsPreviewHost: DashboardPanelsHost {
    public let context: DashboardContext
    public let storageKey = "preview"
    @Published public var isShowingMapOverview = false
    @Published public var lastHistoryTarget: HistoryTarget?
    /// The names of what pages said has no native version, newest last.
    @Published public private(set) var unavailable: [String] = []
    /// Whether the history and the activity can be read; `false` draws the pages' failure.
    public var canReadHistory = true
    public var energyPreferences = DashboardPanelsPreviewFixtures.energyPreferences
    /// What happens before the energy pages are answered, for a test to hold an answer back.
    public var beforeEnergyInfo: (() async -> Void)?
    public var currency: String? = "EUR"
    /// The issues the repairs page lists; `nil` draws its failure.
    public var repairsPage: RepairsPage? = DashboardPanelsPreviewFixtures.repairs
    public var discoveredFlows = DashboardPanelsPreviewFixtures.discoveredFlows
    /// Whether the registries can be read; `false` draws the settings pages' failure.
    public var canReadRegistries = true
    /// Answers of the registries that are not the fixtures' own; `nil` for a request leaves it to those.
    public var configAnswer: ((ConfigServerRequest) -> HADashboardValue?)?
    /// What the profile reads and changes.
    public let profileServer: DashboardProfilePreviewServer
    /// Where what the server has at a path is instead, for a page to load it.
    public var addresses: [String: URL] = [:]
    /// How many times the profile asked to log out.
    @Published public private(set) var logOutRequests = 0
    /// What the system's pages and the developer tools read and change.
    public let systemServer = DashboardSystemPreviewServer()
    /// The state the server's core is said to be in.
    @Published public var coreState = ServerCoreState.running
    /// What the server says of its startup to whoever follows it, oldest first; it then says no
    /// more, as a server that is where its last message said. `nil` for a server that tells
    /// nothing of its startup.
    public var bootstrapProgressMessages: [HADashboardValue]? = [DashboardStartupPreviewFixtures.started]

    public init(context: DashboardContext = DashboardPanelsPreviewFixtures.context) {
        self.context = context
        self.profileServer = DashboardProfilePreviewServer(language: context.presenter.wording.userData)
    }

    public func surroundings() -> some ViewModifier {
        PreviewSurroundings(context: context)
    }

    public func presentations(transitionNamespace: Namespace.ID) -> some ViewModifier {
        PreviewSurroundings(context: context)
    }

    public func viewPicker(
        title: String,
        views: [DashboardViewChoice],
        selection: String,
        onSelect: @escaping (String) -> Void
    ) -> some ViewModifier {
        PreviewViewPicker(views: views, selection: selection, onSelect: onSelect)
    }

    public func presentUnavailable(_ name: String) {
        unavailable.append(name)
    }

    /// More of the server's words, by key: given to who asks for their integration and category, as
    /// a server does, over the fixtures' own.
    public var flowWords: [String: String] = [:]
    /// What the flows' pages asked, oldest first.
    @Published public private(set) var flowRequests: [DataEntryFlowServerRequest] = []

    public func dataEntryFlow(_ request: DataEntryFlowServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        flowRequests.append(request)
        if case let .translations(category, integrations) = request, !flowWords.isEmpty {
            let prefixes = integrations.map { "component.\($0).\(category.rawValue)." }
            let asked = flowWords.filter { word in prefixes.contains { word.key.hasPrefix($0) } }
            if !asked.isEmpty {
                return .success(["resources": .object(asked.mapValues(HADashboardValue.string))])
            }
        }
        return DashboardFlowPreviewFixtures.answer(request)
    }

    public func history(of entityIds: [String], in interval: DateInterval) async -> [String: [DashboardHistoryPoint]]? {
        guard canReadHistory else {
            return nil
        }
        return Dictionary(uniqueKeysWithValues: entityIds.map { entityId in
            (entityId, DashboardPanelsPreviewFixtures.history(of: entityId, in: interval))
        })
    }

    public func logbook(of entityIds: [String], in interval: DateInterval) async -> [HADashboardValue]? {
        canReadHistory ? DashboardPanelsPreviewFixtures.logbook(of: entityIds, in: interval) : nil
    }

    public func energyChanges(of statisticIds: [String], in interval: DateInterval, period: EnergyPeriod) async
        -> EnergyChanges? {
        DashboardPanelsPreviewFixtures.energyChanges(
            of: statisticIds,
            from: interval.start,
            to: interval.end,
            step: period == .day ? .hour : .day
        )
    }

    public func energyChanges(
        of statisticIds: [String],
        in range: EnergyDateRange,
        period: EnergyStatisticsPeriod
    ) async -> EnergyChanges? {
        let step: Calendar.Component = switch period {
        case .fiveMinutes: .minute
        case .hour: .hour
        case .day: .day
        case .month: .month
        }
        return DashboardPanelsPreviewFixtures.energyChanges(
            of: statisticIds,
            from: range.start,
            to: range.end,
            step: step
        )
    }

    public func energyInfo() async -> EnergyInfo {
        await beforeEnergyInfo?()
        return EnergyInfo()
    }

    public func statisticsMetadata(of statisticIds: [String]) async -> [String: (name: String?, unit: String?)] {
        DashboardPanelsPreviewFixtures.energyMetadata.filter { statisticIds.contains($0.key) }
    }

    public func repairs() async -> RepairsPage? {
        repairsPage
    }

    public func setIgnored(_ isIgnored: Bool, issue: RepairsIssue) async -> String? {
        nil
    }

    public var discoveredFlowIds: [String] {
        discoveredFlows.map(\.flowId)
    }

    public func discoveredDevices() async -> DiscoveredDevicesPage {
        DiscoveredDevicesPage(
            flows: discoveredFlows,
            translations: [:],
            integrationName: context.presenter.integrationName
        )
    }

    public func ignore(_ row: DiscoveredDeviceRow) async -> String? {
        nil
    }

    public func config(_ request: ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        canReadRegistries
            ? .success(configAnswer?(request) ?? DashboardConfigPreviewFixtures.answer(request))
            : .failure(DashboardPanelError(message: "The server could not be reached."))
    }

    public func browseMedia(player: MediaBrowsePlayer, item: MediaBrowseItem?) async
        -> Result<MediaBrowseItem, DashboardPanelError> {
        .success(DashboardMediaPreviewLibrary.folder(for: item))
    }

    public func resolveMedia(contentId: String) async -> Result<ResolvedMedia, DashboardPanelError> {
        .failure(DashboardPanelError(message: "Nothing plays without a server."))
    }

    public func serverURL(_ path: String) async -> URL? {
        addresses[path] ?? URL(string: path)
    }

    public func profile(_ request: ProfileServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        profileServer.answer(request)
    }

    public func logOut() {
        logOutRequests += 1
    }

    public func system(_ request: SystemServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        systemServer.answer(request)
    }

    public func events(ofType eventType: String) -> AsyncStream<HADashboardValue> {
        DashboardSystemPreviewFixtures.events(ofType: eventType)
    }

    public func bootstrapProgress() -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard let bootstrapProgressMessages else {
                continuation.finish()
                return
            }
            bootstrapProgressMessages.forEach { continuation.yield($0) }
        }
    }

    /// The views as a menu in the bar.
    private struct PreviewViewPicker: ViewModifier {
        let views: [DashboardViewChoice]
        let selection: String
        let onSelect: (String) -> Void

        func body(content: Content) -> some View {
            content.toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        ForEach(views) { view in
                            Button(view.title ?? view.id) { onSelect(view.id) }
                        }
                    } label: {
                        Text(views.first { $0.id == selection }?.title ?? selection)
                    }
                }
            }
        }
    }

    /// The context the pages read, and nothing else.
    private struct PreviewSurroundings: ViewModifier {
        let context: DashboardContext

        func body(content: Content) -> some View {
            content.environmentObject(context)
        }
    }
}
