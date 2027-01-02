import HADashboardUIKit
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
    /// Whether ``logOut()`` ends the session, so its button is drawn as one that cannot be undone.
    /// Not for a host that only leads to where its servers are managed.
    var isLogOutDestructive: Bool { get }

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

    // MARK: Registries

    /// Reads what the settings' pages about the home's registries show: the server's answer, or
    /// what it said went wrong.
    func config(_ request: ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    // MARK: System and developer tools

    /// Reads what the system's pages show, or asks the server to do what they offer: the server's
    /// answer, or what it said went wrong.
    func system(_ request: SystemServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    /// The events of a type the server fires from now on, or of every type when it is empty, as
    /// the developer tools listen to them. The stream ends when the server stops sending them.
    func events(ofType eventType: String) -> AsyncStream<HADashboardValue>

    // MARK: Startup

    /// The state the server's core is in, which says whether it is still starting
    /// (``DashboardServerData/coreState`` reads it from the server's configuration). The startup
    /// details are drawn again when it changes, as the host says it does.
    var coreState: ServerCoreState { get }
    /// How far the server's startup is, as it says through its `subscribe_bootstrap_progress`
    /// subscription: where it is at once, then again as it moves, the last time once it runs. Each
    /// message is read as a ``BootstrapProgress``. A stream that ends before its first message
    /// says the server tells nothing of its startup, as one from before it had the subscription
    /// does.
    func bootstrapProgress() -> AsyncStream<HADashboardValue>

    // MARK: Data entry flows

    /// Asks what the pages that run data entry flows ask: a flow's steps over the server's REST
    /// API, the integrations that can be set up, a flow's words. The server's answer (for a
    /// request that answers nothing, `null`), or what it said went wrong.
    func dataEntryFlow(_ request: DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
}

public extension DashboardPanelsHost {
    var isLogOutDestructive: Bool {
        true
    }

    func system(_ request: SystemServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }

    func events(ofType eventType: String) -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }

    /// A host that says nothing else says what the context knows: running, or not. One that draws
    /// the home while the server starts (``DashboardGenerator/drawsHomeWhileStarting``) tells the
    /// context it runs, so it has to answer this itself.
    var coreState: ServerCoreState {
        context.hass.isRunning ? .running : .notRunning
    }

    /// A host that does not follow the server's startup has nothing to say of it.
    func bootstrapProgress() -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }

    /// A host that runs no flows answers that it could not: the pages say so where they would
    /// have started one.
    func dataEntryFlow(_ request: DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }
}
