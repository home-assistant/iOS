import Shared
import SwiftUI

/// Puts the native home over the web frontend while the frontend is on the home dashboard.
///
/// Covering rather than replacing is deliberate. The web view stays the one that knows where the
/// user is: a link, a notification or the tab bar moves it, and the native home shows whenever
/// that lands on the home dashboard. What the native home does not draw (another panel, an
/// entity's details) it hands to the page underneath and steps aside for.
///
/// It lives inside the native tab bar's tabs, which the native home always comes with: the web
/// frontend's own sidebar is under the cover, so the bar is the way to every other page.
struct NativeHomeOverlay<BarItems: ToolbarContent>: ViewModifier {
    @ObservedObject private var state = NativeHomeState.shared
    @ObservedObject private var overlayState: WebFrontendOverlayState
    @ObservedObject private var viewModel: NativeHomeViewModel

    private let webViewController: WebViewController?
    private let isActive: Bool
    private let barItems: BarItems

    /// - Parameters:
    ///   - isActive: whether the frontend this covers is the one on screen. The tabs share one
    ///     frontend and one native home, and only the selected tab shows either.
    ///   - barItems: what the tab puts in its bar. The native home's own bar covers the tab's, so
    ///     it shows them itself.
    init(
        viewModel: NativeHomeViewModel,
        overlayState: WebFrontendOverlayState,
        webViewController: WebViewController?,
        isActive: Bool,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        self.viewModel = viewModel
        self.overlayState = overlayState
        self.webViewController = webViewController
        self.isActive = isActive
        self.barItems = barItems()
    }

    func body(content: Content) -> some View {
        let viewPath = state.isEnabled && isActive
            ? NativeHomePath.viewPath(forFrontendPath: overlayState.currentPath)
            : nil
        // The frontend's dialogs (an entity's details, its search, an editor) open over the page
        // underneath, so the native home hides while one is up. It stays in place, to come back as
        // it was.
        let isSteppingAside = overlayState.isMoreInfoDialogOpen || viewModel.isFrontendDialogOpen
        let isCovering = viewPath != nil && !isSteppingAside
        content
            .overlay {
                if let viewPath {
                    NativeHomeView(viewModel: viewModel, frontendViewPath: viewPath) {
                        barItems
                    }
                    .opacity(isSteppingAside ? 0 : 1)
                    .allowsHitTesting(!isSteppingAside)
                    .accessibilityHidden(isSteppingAside)
                    .transition(.opacity)
                }
            }
            .animation(DesignSystem.Animation.easeInOutFaster, value: isSteppingAside)
            .task(id: viewPath != nil) {
                if viewPath != nil {
                    await viewModel.watchFrontendDialogs()
                }
            }
            .onChange(of: isCovering) { isCovering in
                viewModel.setFrontendCovered(isCovering)
            }
            .onAppear {
                viewModel.webViewController = webViewController
                viewModel.setFrontendCovered(isCovering)
            }
            // The action of this form of `onChange` is the one built before the change, so it is
            // the value it is handed that is current, not the property.
            .onChange(of: webViewController) { webViewController in
                viewModel.webViewController = webViewController
                viewModel.setFrontendCovered(isCovering)
            }
    }
}

extension View {
    /// Covers this view, the web frontend, with the native home while the App Labs feature is on
    /// and the frontend is on the home dashboard.
    func nativeHome(
        viewModel: NativeHomeViewModel,
        overlayState: WebFrontendOverlayState,
        webViewController: WebViewController?,
        isActive: Bool,
        @ToolbarContentBuilder barItems: () -> some ToolbarContent
    ) -> some View {
        modifier(NativeHomeOverlay(
            viewModel: viewModel,
            overlayState: overlayState,
            webViewController: webViewController,
            isActive: isActive,
            barItems: barItems
        ))
    }
}
