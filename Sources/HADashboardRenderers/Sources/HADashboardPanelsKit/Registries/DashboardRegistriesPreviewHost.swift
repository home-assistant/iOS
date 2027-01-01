import HADashboardUIKit
import SwiftUI

/// A host with no server behind it for the registry editors and dialogs, for previews, tests and
/// the demo app: everything a page asks is answered by ``DashboardPanelsPreviewHost``, and what
/// the editors read by ``RegistriesPreviewFixtures``. What they would change on the server is only
/// recorded.
@MainActor
public final class DashboardRegistriesPreviewHost: DashboardRegistriesHost {
    /// The host that answers everything the other pages ask.
    public let base: DashboardPanelsPreviewHost
    /// What the editors asked, oldest first.
    @Published public private(set) var requests: [RegistriesServerRequest] = []
    /// What the server says of every change, for a page that should draw its failure.
    public var failure: String?

    public init(context: DashboardContext = DashboardConfigPreviewFixtures.context) {
        self.base = DashboardPanelsPreviewHost(context: context)
    }

    public func registries(_ request: RegistriesServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        requests.append(request)
        if request.changesServer, let failure {
            return .failure(DashboardPanelError(message: failure))
        }
        return .success(RegistriesPreviewFixtures.answer(request))
    }

    // MARK: What the other pages ask

    public var context: DashboardContext { base.context }
    public var storageKey: String { base.storageKey }

    public var isShowingMapOverview: Bool {
        get { base.isShowingMapOverview }
        set { base.isShowingMapOverview = newValue }
    }

    public var lastHistoryTarget: HistoryTarget? {
        get { base.lastHistoryTarget }
        set { base.lastHistoryTarget = newValue }
    }

    public var energyPreferences: EnergyDashboardPreferences { base.energyPreferences }
    public var currency: String? { base.currency }
    public var discoveredFlowIds: [String] { base.discoveredFlowIds }
    public var coreState: ServerCoreState { base.coreState }

    public func surroundings() -> some ViewModifier {
        base.surroundings()
    }

    public func presentations(transitionNamespace: Namespace.ID) -> some ViewModifier {
        base.presentations(transitionNamespace: transitionNamespace)
    }

    public func viewPicker(
        title: String,
        views: [DashboardViewChoice],
        selection: String,
        onSelect: @escaping (String) -> Void
    ) -> some ViewModifier {
        base.viewPicker(title: title, views: views, selection: selection, onSelect: onSelect)
    }

    public func presentUnavailable(_ name: String) {
        base.presentUnavailable(name)
    }

    public func history(of entityIds: [String], in interval: DateInterval) async -> [String: [DashboardHistoryPoint]]? {
        await base.history(of: entityIds, in: interval)
    }

    public func logbook(of entityIds: [String], in interval: DateInterval) async -> [HADashboardValue]? {
        await base.logbook(of: entityIds, in: interval)
    }

    public func energyChanges(of statisticIds: [String], in interval: DateInterval, period: EnergyPeriod) async
        -> EnergyChanges? {
        await base.energyChanges(of: statisticIds, in: interval, period: period)
    }

    public func energyChanges(
        of statisticIds: [String],
        in range: EnergyDateRange,
        period: EnergyStatisticsPeriod
    ) async -> EnergyChanges? {
        await base.energyChanges(of: statisticIds, in: range, period: period)
    }

    public func energyInfo() async -> EnergyInfo {
        await base.energyInfo()
    }

    public func statisticsMetadata(of statisticIds: [String]) async -> [String: (name: String?, unit: String?)] {
        await base.statisticsMetadata(of: statisticIds)
    }

    public func browseMedia(player: MediaBrowsePlayer, item: MediaBrowseItem?) async
        -> Result<MediaBrowseItem, DashboardPanelError> {
        await base.browseMedia(player: player, item: item)
    }

    public func resolveMedia(contentId: String) async -> Result<ResolvedMedia, DashboardPanelError> {
        await base.resolveMedia(contentId: contentId)
    }

    public func serverURL(_ path: String) async -> URL? {
        await base.serverURL(path)
    }

    public func profile(_ request: ProfileServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await base.profile(request)
    }

    public func logOut() {
        base.logOut()
    }

    public func repairs() async -> RepairsPage? {
        await base.repairs()
    }

    public func setIgnored(_ isIgnored: Bool, issue: RepairsIssue) async -> String? {
        await base.setIgnored(isIgnored, issue: issue)
    }

    public func discoveredDevices() async -> DiscoveredDevicesPage {
        await base.discoveredDevices()
    }

    public func ignore(_ row: DiscoveredDeviceRow) async -> String? {
        await base.ignore(row)
    }

    public func config(_ request: ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await base.config(request)
    }

    public func system(_ request: SystemServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await base.system(request)
    }

    public func events(ofType eventType: String) -> AsyncStream<HADashboardValue> {
        base.events(ofType: eventType)
    }

    public func bootstrapProgress() -> AsyncStream<HADashboardValue> {
        base.bootstrapProgress()
    }

    public func dataEntryFlow(_ request: DataEntryFlowServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        await base.dataEntryFlow(request)
    }
}
