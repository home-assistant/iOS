import HADashboardUI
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
    public var currency: String? = "EUR"
    /// The issues the repairs page lists; `nil` draws its failure.
    public var repairsPage: RepairsPage? = DashboardPanelsPreviewFixtures.repairs
    public var discoveredFlows = DashboardPanelsPreviewFixtures.discoveredFlows
    /// What the profile reads and changes.
    public let profileServer: DashboardProfilePreviewServer
    /// How many times the profile asked to log out.
    @Published public private(set) var logOutRequests = 0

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
        EnergyInfo()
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

    public func browseMedia(player: MediaBrowsePlayer, item: MediaBrowseItem?) async
        -> Result<MediaBrowseItem, DashboardPanelError> {
        .success(DashboardMediaPreviewLibrary.folder(for: item))
    }

    public func resolveMedia(contentId: String) async -> Result<ResolvedMedia, DashboardPanelError> {
        .failure(DashboardPanelError(message: "Nothing plays without a server."))
    }

    public func serverURL(_ path: String) async -> URL? {
        URL(string: path)
    }

    public func profile(_ request: ProfileServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        profileServer.answer(request)
    }

    public func logOut() {
        logOutRequests += 1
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
