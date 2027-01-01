import HADashboardUIKit
import SwiftUI

/// A host with no server behind it for the voice assistants' and Cloud's pages, for previews,
/// tests and the demo app: everything else a page needs is ``DashboardPanelsPreviewHost``'s, what
/// these pages read and change is ``DashboardVoicePreviewServer``'s.
@MainActor
public final class DashboardVoicePreviewHost: DashboardVoiceHost {
    public let panels: DashboardPanelsPreviewHost
    /// What the pages read and change.
    public let server: DashboardVoicePreviewServer
    /// The pipelines a conversation was started with, newest last; `nil` for the preferred one.
    @Published public private(set) var conversations: [String?] = []

    public init(panels: DashboardPanelsPreviewHost, server: DashboardVoicePreviewServer) {
        self.panels = panels
        self.server = server
    }

    /// The fixture host of the settings' pages, and a fixture server of its own.
    public convenience init() {
        self.init(
            panels: DashboardPanelsPreviewHost(context: DashboardVoicePreviewFixtures.context),
            server: DashboardVoicePreviewServer()
        )
    }

    public func voice(_ request: VoiceServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        server.answer(request)
    }

    public func cloudAccount(_ request: VoiceServerRequest) async -> Result<HADashboardValue, VoiceServerError> {
        server.cloudAccount(request)
    }

    public func voiceEvents(_ subscription: VoiceServerSubscription) -> AsyncStream<HADashboardValue> {
        server.events(subscription)
    }

    public func startConversation(pipelineId: String?) {
        conversations.append(pipelineId)
    }

    // MARK: What every page needs, as the fixture host of the other pages answers it

    public var context: DashboardContext { panels.context }
    public var storageKey: String { panels.storageKey }

    public var isShowingMapOverview: Bool {
        get { panels.isShowingMapOverview }
        set { panels.isShowingMapOverview = newValue }
    }

    public var lastHistoryTarget: HistoryTarget? {
        get { panels.lastHistoryTarget }
        set { panels.lastHistoryTarget = newValue }
    }

    public var energyPreferences: EnergyDashboardPreferences { panels.energyPreferences }
    public var currency: String? { panels.currency }
    public var discoveredFlowIds: [String] { panels.discoveredFlowIds }
    public var coreState: ServerCoreState { panels.coreState }

    public func surroundings() -> some ViewModifier {
        panels.surroundings()
    }

    public func presentations(transitionNamespace: Namespace.ID) -> some ViewModifier {
        panels.presentations(transitionNamespace: transitionNamespace)
    }

    public func viewPicker(
        title: String,
        views: [DashboardViewChoice],
        selection: String,
        onSelect: @escaping (String) -> Void
    ) -> some ViewModifier {
        panels.viewPicker(title: title, views: views, selection: selection, onSelect: onSelect)
    }

    public func presentUnavailable(_ name: String) {
        panels.presentUnavailable(name)
    }

    public func history(of entityIds: [String], in interval: DateInterval) async -> [String: [DashboardHistoryPoint]]? {
        await panels.history(of: entityIds, in: interval)
    }

    public func logbook(of entityIds: [String], in interval: DateInterval) async -> [HADashboardValue]? {
        await panels.logbook(of: entityIds, in: interval)
    }

    public func energyChanges(of statisticIds: [String], in interval: DateInterval, period: EnergyPeriod) async
        -> EnergyChanges? {
        await panels.energyChanges(of: statisticIds, in: interval, period: period)
    }

    public func energyChanges(
        of statisticIds: [String],
        in range: EnergyDateRange,
        period: EnergyStatisticsPeriod
    ) async -> EnergyChanges? {
        await panels.energyChanges(of: statisticIds, in: range, period: period)
    }

    public func energyInfo() async -> EnergyInfo {
        await panels.energyInfo()
    }

    public func statisticsMetadata(of statisticIds: [String]) async -> [String: (name: String?, unit: String?)] {
        await panels.statisticsMetadata(of: statisticIds)
    }

    public func browseMedia(player: MediaBrowsePlayer, item: MediaBrowseItem?) async
        -> Result<MediaBrowseItem, DashboardPanelError> {
        await panels.browseMedia(player: player, item: item)
    }

    public func resolveMedia(contentId: String) async -> Result<ResolvedMedia, DashboardPanelError> {
        await panels.resolveMedia(contentId: contentId)
    }

    public func serverURL(_ path: String) async -> URL? {
        await panels.serverURL(path)
    }

    public func profile(_ request: ProfileServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await panels.profile(request)
    }

    public func logOut() {
        panels.logOut()
    }

    public func repairs() async -> RepairsPage? {
        await panels.repairs()
    }

    public func setIgnored(_ isIgnored: Bool, issue: RepairsIssue) async -> String? {
        await panels.setIgnored(isIgnored, issue: issue)
    }

    public func discoveredDevices() async -> DiscoveredDevicesPage {
        await panels.discoveredDevices()
    }

    public func ignore(_ row: DiscoveredDeviceRow) async -> String? {
        await panels.ignore(row)
    }

    public func config(_ request: ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await panels.config(request)
    }

    public func system(_ request: SystemServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await panels.system(request)
    }

    public func events(ofType eventType: String) -> AsyncStream<HADashboardValue> {
        panels.events(ofType: eventType)
    }

    public func bootstrapProgress() -> AsyncStream<HADashboardValue> {
        panels.bootstrapProgress()
    }

    public func dataEntryFlow(_ request: DataEntryFlowServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        await panels.dataEntryFlow(request)
    }
}
