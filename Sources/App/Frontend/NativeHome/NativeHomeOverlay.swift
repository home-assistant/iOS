import Shared
import SwiftUI

/// Covers the web frontend with a native view while the frontend is on a dashboard the app can
/// draw: the built-in home dashboard, or a view of one of the user's own whose cards all have a
/// native version.
///
/// The web view stays underneath and stays the router: everything the native view does not draw
/// itself is opened there, and shows as soon as the frontend's address is one the app does not
/// cover.
struct NativeHomeOverlay<BarItems: ToolbarContent>: ViewModifier {
    @ObservedObject private var state = NativeHomeState.shared
    @ObservedObject private var configuration = NativeHomeConfiguration.shared
    @ObservedObject private var overlayState: WebFrontendOverlayState
    @ObservedObject private var viewModel: NativeHomeViewModel
    /// What the dashboard's cards and badges are transition sources in, for the sheets they open.
    @Namespace private var transitionNamespace
    /// Which overlay this is, among the ones the tabs have, when it says it is covering the frontend.
    @State private var overlayID = UUID()

    private let webViewController: WebViewController?
    private let isActive: Bool
    private let barItems: BarItems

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
        let isOn = state.isEnabled && isActive
        // Until the frontend has loaded and said where it is, the page it was on when the app was
        // last open stands in for it, so that what was saved from then can be shown at once.
        let frontendPath = overlayState.currentPath ?? viewModel.launchPath
        let location = isOn ? viewModel.router.nativeLocation(forFrontendPath: frontendPath) : nil
        // The dashboard of the user's the frontend is on, whether or not it can be drawn: it has to
        // be read to know.
        let userDashboardPath: String? = if case let .dashboard(urlPath, _) = location { urlPath } else { nil }
        let isDrawing: Bool = switch location {
        case .home: true
        case let .dashboard(urlPath, viewPath): viewModel.userView(urlPath: urlPath, viewPath: viewPath) != nil
        case nil: false
        }
        // The frontend's dialogs (an entity's details, its search, an editor) open over the page
        // underneath, so the native view hides while one is up. It stays in place, to come back as
        // it was.
        let isSteppingAside = overlayState.isMoreInfoDialogOpen || viewModel.isFrontendDialogOpen
        let isCovering = isDrawing && !isSteppingAside
        content
            .overlay {
                Group {
                    switch location {
                    case let .home(viewPath):
                        NativeHomeView(viewModel: viewModel, frontendViewPath: viewPath) {
                            barItems
                        }
                    case let .dashboard(urlPath, viewPath):
                        if viewModel.userView(urlPath: urlPath, viewPath: viewPath) != nil {
                            NativeDashboardView(viewModel: viewModel, urlPath: urlPath, viewPath: viewPath) {
                                barItems
                            }
                        }
                    case nil:
                        EmptyView()
                    }
                }
                .opacity(isSteppingAside ? 0 : 1)
                .allowsHitTesting(!isSteppingAside)
                .accessibilityHidden(isSteppingAside)
                .environment(\.dashboardIsObscured, isSteppingAside)
                .environment(\.dashboardTransitionNamespace, transitionNamespace)
                .environment(\.dashboardStatusMessage, viewModel.statusMessage)
                .transition(.opacity)
            }
            .animation(DesignSystem.Animation.easeInOutFaster, value: isSteppingAside)
            // What a tap presents over the dashboard.
            .modifier(NativeHomePresentations(
                viewModel: viewModel,
                transitionNamespace: transitionNamespace,
                isInSheet: false
            ))
            // An area of the home, out of its tile on the overview.
            .sheet(item: viewModel.router.binding(\.areaSheet)) { sheet in
                NativeHomeSheetView(viewModel: viewModel, sheet: sheet, sourceNamespace: transitionNamespace)
            }
            // The experiment's configuration, from the debug menu. Every tab has this overlay: the
            // one on screen presents.
            .sheet(isPresented: Binding(
                get: { configuration.isPresented && isOn },
                set: { configuration.isPresented = $0 }
            )) {
                NativeHomeConfigurationSheet()
            }
            // The user's dashboards are only known once the server has been asked, which the home
            // dashboard may never get to do when the app opens on another tab.
            .task(id: isOn) {
                if isOn {
                    await viewModel.start()
                }
            }
            .task(id: userDashboardPath) {
                if let userDashboardPath {
                    await viewModel.loadDashboard(urlPath: userDashboardPath)
                }
            }
            .task(id: isDrawing) {
                if isDrawing {
                    await viewModel.frontend.watchDialogs()
                }
            }
            .onChange(of: isCovering) { isCovering in
                viewModel.setCovering(isCovering, by: overlayID)
            }
            .onDisappear {
                viewModel.setCovering(false, by: overlayID)
            }
            .onChange(of: overlayState.currentPath) { path in
                viewModel.frontendPath = path
                viewModel.router.frontendDidMove(to: path)
            }
            .onAppear {
                viewModel.frontend.webViewController = webViewController
                viewModel.frontendPath = overlayState.currentPath
                viewModel.setCovering(isCovering, by: overlayID)
            }
            // The action of this form of `onChange` is the one built before the change, so it is
            // the value it is handed that is current, not the property.
            .onChange(of: webViewController) { webViewController in
                viewModel.frontend.webViewController = webViewController
                viewModel.frontend.setCovered(viewModel.isCoveringFrontend)
            }
    }
}

extension View {
    /// Draws the dashboards the app has a native version of over this view, which is the web
    /// frontend showing the same server.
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
