import HADashboardUI
import SwiftUI

/// What the pages need from the app that shows them: the dashboard context, the server's answers
/// the pages read beyond what the context holds, a place to keep what they remember, and the
/// app's own surroundings and presentations.
///
/// The app's model of a server conforms; previews and the demo use a stand-in.
@MainActor
public protocol DashboardPanelsHost: ObservableObject {
    /// What every page, and every sheet a page opens, is drawn inside: the host's environment
    /// (its theme, how it frames a web page…).
    associatedtype Surroundings: ViewModifier
    /// What the host presents over its pages (details, cameras, alerts), applied by a page that
    /// covers them with a sheet of its own, so they show over that sheet.
    associatedtype Presentations: ViewModifier
    /// How a page offers the views it goes between (the energy dashboard's views, the to-do
    /// lists), in the picker the host's settings choose.
    associatedtype ViewPicker: ViewModifier

    var context: DashboardContext { get }

    /// What tells this server's remembered choices apart from another's, for the keys a page
    /// keeps them under.
    var storageKey: String { get }

    func surroundings() -> Surroundings
    func presentations(transitionNamespace: Namespace.ID) -> Presentations
    func viewPicker(
        title: String,
        views: [DashboardViewChoice],
        selection: String,
        onSelect: @escaping (String) -> Void
    ) -> ViewPicker

    /// Says that something the page offers has no native version yet, by its name.
    func presentUnavailable(_ name: String)

    /// Whether the map's list of places is up, for the host to hold back what it would present
    /// under it.
    var isShowingMapOverview: Bool { get set }

    // MARK: History and logbook

    /// The states a set of entities went through over a stretch, by entity. `nil` when the server
    /// could not be asked.
    func history(of entityIds: [String], in interval: DateInterval) async -> [String: [DashboardHistoryPoint]]?
    /// What happened over a stretch, newest first: to a set of entities, or anywhere when it is
    /// empty. `nil` when the server could not be asked.
    func logbook(of entityIds: [String], in interval: DateInterval) async -> [HADashboardValue]?
    /// The sources the history page last showed, to open on again.
    var lastHistoryTarget: HistoryTarget? { get set }

    // MARK: Energy

    var energyPreferences: EnergyDashboardPreferences { get }
    /// The currency the server counts costs in.
    var currency: String? { get }
    func energyChanges(of statisticIds: [String], in interval: DateInterval, period: EnergyPeriod) async
        -> EnergyChanges?
    func energyChanges(of statisticIds: [String], in range: EnergyDateRange, period: EnergyStatisticsPeriod) async
        -> EnergyChanges?
    func energyInfo() async -> EnergyInfo
    func statisticsMetadata(of statisticIds: [String]) async -> [String: (name: String?, unit: String?)]

    // MARK: Media

    /// A folder of the media a player offers, or of the server's own media for this device: the
    /// root when `item` is `nil`.
    func browseMedia(player: MediaBrowsePlayer, item: MediaBrowseItem?) async
        -> Result<MediaBrowseItem, DashboardPanelError>
    /// Where a piece of the server's media can be fetched from, to play it on this device.
    func resolveMedia(contentId: String) async -> Result<ResolvedMedia, DashboardPanelError>
    /// The address of something the server serves, to play or show it on this device.
    func serverURL(_ path: String) async -> URL?

    // MARK: Profile

    /// Reads or changes what the profile shows: the server's answer, or what it said went wrong.
    /// Once something that changes how the pages are drawn is saved
    /// (``ProfileServerRequest/changesHowPagesAreDrawn``), the host reads again what it draws them
    /// from, so the change shows on them.
    func profile(_ request: ProfileServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    /// The user asked to log out from the profile. The app keeps its servers in its own settings,
    /// so what that means is the host's to decide.
    func logOut()

    // MARK: Settings

    /// The issues the integrations raised, for the repairs page. `nil` when the server could not
    /// be asked.
    func repairs() async -> RepairsPage?
    /// Ignores an issue, or stops ignoring it. The error to say when it failed.
    func setIgnored(_ isIgnored: Bool, issue: RepairsIssue) async -> String?
    /// The ids of the discovery flows in progress, which the discovered devices page follows.
    var discoveredFlowIds: [String] { get }
    func discoveredDevices() async -> DiscoveredDevicesPage
    /// Ignores a device an integration discovered. The error to say when it failed.
    func ignore(_ row: DiscoveredDeviceRow) async -> String?
}
