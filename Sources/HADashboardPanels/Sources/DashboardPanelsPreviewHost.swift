import HADashboardUI
import SwiftUI

/// A host with no server behind it, for previews, tests and the demo app: the preview fixtures'
/// states, no history, no energy, no issues and no discovered devices. What a page would present
/// is only recorded.
@MainActor
public final class DashboardPanelsPreviewHost: DashboardPanelsHost {
    public let context: DashboardContext
    public let storageKey = "preview"
    @Published public var isShowingMapOverview = false
    @Published public var lastHistoryTarget: HistoryTarget?
    /// The names of what pages said has no native version, newest last.
    @Published public private(set) var unavailable: [String] = []

    public init(context: DashboardContext = DashboardPreviewFixtures.context) {
        self.context = context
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
        [:]
    }

    public func logbook(of entityIds: [String], in interval: DateInterval) async -> [HADashboardValue]? {
        []
    }

    public var energyPreferences: EnergyDashboardPreferences {
        EnergyDashboardPreferences()
    }

    public var currency: String? {
        nil
    }

    public func energyChanges(of statisticIds: [String], in interval: DateInterval, period: EnergyPeriod) async
        -> EnergyChanges? {
        nil
    }

    public func energyChanges(
        of statisticIds: [String],
        in range: EnergyDateRange,
        period: EnergyStatisticsPeriod
    ) async -> EnergyChanges? {
        nil
    }

    public func energyInfo() async -> EnergyInfo {
        EnergyInfo()
    }

    public func statisticsMetadata(of statisticIds: [String]) async -> [String: (name: String?, unit: String?)] {
        [:]
    }

    public func repairs() async -> RepairsPage? {
        RepairsPage(issues: [])
    }

    public func setIgnored(_ isIgnored: Bool, issue: RepairsIssue) async -> String? {
        nil
    }

    public var discoveredFlowIds: [String] {
        []
    }

    public func discoveredDevices() async -> DiscoveredDevicesPage {
        DiscoveredDevicesPage(flows: [], translations: [:]) { $0 }
    }

    public func ignore(_ row: DiscoveredDeviceRow) async -> String? {
        nil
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
