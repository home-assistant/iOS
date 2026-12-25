import Combine
import Shared
import SwiftUI
import UIKit

/// Observable state the `WebViewController` publishes to its SwiftUI host (`HomeAssistantView`) so blocking
/// screens can be layered over the web view in SwiftUI (a `ZStack`) instead of presented as UIKit
/// modals/subviews — letting app-level sheets (e.g. Settings) float over them without tearing them down.
@MainActor
final class WebFrontendOverlayState: ObservableObject {
    /// True when the active server has no usable URL; drives the no-active-URL overlay.
    @Published var showsNoActiveURL = false

    /// Non-nil while the disconnected/unauthenticated empty state should be shown.
    @Published var emptyState: EmptyStateContent?

    @Published var offlineDashboard: OfflineDashboard.Entry?
    var dashboardRequestURL: URL?
    var dashboardImage: UIImage?
    var offlineRead: Task<Void, Never>?

    func resetDashboard() {
        offlineRead?.cancel()
        offlineRead = nil
        dashboardImage = nil
        dashboardRequestURL = nil
        if offlineDashboard != nil { offlineDashboard = nil }
    }

    @Published var isLoading = false

    /// Last connection state reported by the web frontend external bus.
    @Published var connectionState: FrontEndConnectionState = .unknown

    /// Path of the frontend page currently displayed, without query or fragment.
    @Published var currentPath: String?

    /// Fires when something other than the user's own taps in the frontend navigates it (deep links,
    /// notifications, App Intents), so a host that has the frontend off screen can bring it back.
    let externalNavigationRequests = PassthroughSubject<Void, Never>()

    /// Fires when the scene showing the frontend becomes active after having been in the background, so the
    /// host can give a stand-by loader that is still up another watchdog round.
    let sceneReturnedFromBackground = PassthroughSubject<Void, Never>()

    /// Fires when something presented over the frontend (Assist) goes away, so the host can give a stand-by
    /// loader that is still up another watchdog round: a round spent while the frontend was hidden probed a
    /// page that had nowhere to render.
    let frontendUncovered = PassthroughSubject<Void, Never>()

    /// True while the frontend's more-info dialog is up, as reported over the external bus. The App Labs
    /// tab bar steps aside for it and comes back when the dialog closes or the frontend moves on to
    /// another route; see `WebViewController+OnscreenContent`.
    @Published var isMoreInfoDialogOpen = false

    /// Theme color for the top status-bar inset, drawn by `HomeAssistantView` over the (always edge-to-edge)
    /// web view. Nil when there should be no themed bar — i.e. edge-to-edge / full-screen is enabled, or on
    /// Catalyst (where the native status-bar view handles it).
    @Published var statusBarColor: UIColor?

    /// The edges the web view runs to: all of them, or not the top one while the themed bar is there.
    var ignoredSafeAreaEdges: Edge.Set {
        statusBarColor == nil ? .all : [.horizontal, .bottom]
    }

    /// Data + actions to render the empty state as a SwiftUI overlay in `HomeAssistantStandByView`. Built by
    /// `WebViewController`, which owns the connection state and the actions (retry / settings / error
    /// details / re-auth / certificate import).
    struct EmptyStateContent {
        let style: WebViewEmptyStateStyle
        let server: Server
        let showsErrorDetailsButton: Bool
        let availableReauthURLTypes: [ConnectionInfo.URLType]
        let retryAction: () -> Void
        let settingsAction: () -> Void
        let errorDetailsAction: () -> Void
        let reauthAction: (ConnectionInfo.URLType) -> Void
        /// Primary action of the certificate styles: trusts the server certificate or opens the client
        /// certificate import, whichever the style is about.
        let certificateAction: () -> Void
        let dismissAction: () -> Void
    }
}
