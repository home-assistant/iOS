import HADashboardUIKit
import SwiftUI

/// A host with no server behind it for the pages of this folder, for previews, tests and the demo
/// app: everything else a page needs is ``DashboardPanelsPreviewHost``'s, and the requests of this
/// folder are answered from canned answers, by what the call is (``SystemPagesServerCall/key``).
/// What a page asked is recorded; nothing is changed anywhere.
@MainActor
public final class DashboardSystemPagesPreviewHost: DashboardSystemPagesHost {
    /// The host everything that is not of this folder is asked from.
    public let panels: DashboardPanelsPreviewHost
    /// The answers, by the call's key. A request that changes the server and has none is answered
    /// with `null`; one that reads and has none fails, as on a server without the integration.
    public var answers: [String: HADashboardValue]
    /// What a call is refused with, by its key: to draw a page's failure, or a wrong password.
    public var refusals: [String: SystemPagesServerError] = [:]
    /// What the server says to every request while it is set.
    public var refusal: SystemPagesServerError?
    /// What the pages asked, oldest first.
    @Published public private(set) var requests: [SystemPagesServerRequest] = []
    /// What each subscription sends, oldest first, by its call's key; it then says no more.
    public var subscriptionMessages: [String: [HADashboardValue]]
    /// How many subscriptions still have something to send, which a test drawing a page waits for.
    public private(set) var openSubscriptions = 0

    /// - Parameter panels: The host behind it; one over the settings' fixtures when `nil`.
    public init(panels: DashboardPanelsPreviewHost? = nil) {
        self.panels = panels ?? DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        var answers: [String: HADashboardValue] = [:]
        var messages: [String: [HADashboardValue]] = [:]
        for fixtures in Self.fixtures {
            answers.merge(fixtures.answers) { _, new in new }
            messages.merge(fixtures.subscriptionMessages) { _, new in new }
        }
        self.answers = answers
        self.subscriptionMessages = messages
    }

    /// The canned answers of each group of pages.
    private static var fixtures: [SystemPagesPreviewAnswers] {
        [
            SystemPagesBackupFixtures.preview,
            SystemPagesCoreFixtures.preview,
            SystemPagesMachineFixtures.preview,
            SystemPagesToolsFixtures.preview,
        ]
    }

    public func systemPages(_ request: SystemPagesServerRequest) async
        -> Result<HADashboardValue, SystemPagesServerError> {
        requests.append(request)
        let call = request.call
        if let refusal = refusal ?? refusals[call.key] {
            return .failure(refusal)
        }
        if let answer = answers[call.key] {
            return .success(answer)
        }
        return call.changesServer ? .success(.null) : .failure(SystemPagesServerError(code: "unknown_command"))
    }

    public func systemPagesEvents(_ subscription: SystemPagesSubscription) -> AsyncStream<HADashboardValue> {
        var messages = (subscriptionMessages[subscription.call.key] ?? [])[...]
        openSubscriptions += 1
        // One at a time, as the page takes them: it is done once it asks for one more than there are.
        return AsyncStream { @MainActor in
            if let message = messages.popFirst() {
                return message
            }
            self.openSubscriptions -= 1
            return nil
        }
    }

    // MARK: Everything else: the panels' preview host

    public var context: DashboardContext { panels.context }
    public var storageKey: String { panels.storageKey }

    public func surroundings() -> DashboardPanelsPreviewHost.Surroundings {
        panels.surroundings()
    }

    public func presentations(transitionNamespace: Namespace.ID) -> DashboardPanelsPreviewHost.Presentations {
        panels.presentations(transitionNamespace: transitionNamespace)
    }

    public func viewPicker(
        title: String,
        views: [DashboardViewChoice],
        selection: String,
        onSelect: @escaping (String) -> Void
    ) -> DashboardPanelsPreviewHost.ViewPicker {
        panels.viewPicker(title: title, views: views, selection: selection, onSelect: onSelect)
    }

    public func presentUnavailable(_ name: String) {
        panels.presentUnavailable(name)
    }

    public var isShowingMapOverview: Bool {
        get { panels.isShowingMapOverview }
        set { panels.isShowingMapOverview = newValue }
    }

    public func history(of entityIds: [String], in interval: DateInterval) async -> [String: [DashboardHistoryPoint]]? {
        await panels.history(of: entityIds, in: interval)
    }

    public func logbook(of entityIds: [String], in interval: DateInterval) async -> [HADashboardValue]? {
        await panels.logbook(of: entityIds, in: interval)
    }

    public var lastHistoryTarget: HistoryTarget? {
        get { panels.lastHistoryTarget }
        set { panels.lastHistoryTarget = newValue }
    }

    public var energyPreferences: EnergyDashboardPreferences { panels.energyPreferences }
    public var currency: String? { panels.currency }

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

    public var discoveredFlowIds: [String] { panels.discoveredFlowIds }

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

    public var coreState: ServerCoreState { panels.coreState }

    public func bootstrapProgress() -> AsyncStream<HADashboardValue> {
        panels.bootstrapProgress()
    }

    public func dataEntryFlow(_ request: DataEntryFlowServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        await panels.dataEntryFlow(request)
    }
}
