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
    @ObservedObject private var overlayState: WebFrontendOverlayState
    @ObservedObject private var viewModel: NativeHomeViewModel
    /// What the dashboard's cards and badges are transition sources in, for the sheets they open.
    @Namespace private var transitionNamespace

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
        let location = isOn ? viewModel.nativeLocation(forFrontendPath: overlayState.currentPath) : nil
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
                .transition(.opacity)
            }
            .animation(DesignSystem.Animation.easeInOutFaster, value: isSteppingAside)
            // An entity's details, over whichever dashboard asked for them.
            .sheet(item: $viewModel.moreInfo) { target in
                DashboardMoreInfoView(
                    entity: viewModel.context.states.observable(for: target.entityId),
                    onClose: { viewModel.moreInfo = nil },
                    onOpenFrontendDialog: { viewModel.showFrontendMoreInfo(entityId: target.entityId) }
                )
                .environmentObject(viewModel.context)
                .presentationDetents(DashboardMoreInfoView.detents(forEntityId: target.entityId))
                // Out of the card or badge that was tapped.
                .modify { view in
                    if #available(iOS 18.0, *), let sourceID = target.sourceID {
                        view.navigationTransition(.zoom(sourceID: sourceID, in: transitionNamespace))
                    } else {
                        view
                    }
                }
            }
            // A page with no native version, over the dashboard rather than in its place.
            .sheet(item: $viewModel.webPage) { page in
                NativeHomeWebSheet(
                    server: viewModel.server,
                    page: page,
                    transitionNamespace: transitionNamespace,
                    onNavigate: { viewModel.webPageDidNavigate(to: $0) },
                    onClose: { viewModel.webPage = nil }
                )
            }
            // What a tap asked for and the native view cannot do is said, not swapped for
            // something else.
            .alert(
                L10n.NativeHome.Unsupported.title,
                isPresented: Binding(
                    get: { viewModel.unsupportedAction != nil },
                    set: { isPresented in
                        if !isPresented {
                            viewModel.unsupportedAction = nil
                        }
                    }
                ),
                presenting: viewModel.unsupportedAction
            ) { _ in
                Button(L10n.okLabel, role: .cancel) {}
            } message: { action in
                Text(action.message)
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
                    await viewModel.watchFrontendDialogs()
                }
            }
            .onChange(of: isCovering) { isCovering in
                viewModel.setFrontendCovered(isCovering)
            }
            .onChange(of: overlayState.currentPath) { path in
                viewModel.frontendPath = path
            }
            .onAppear {
                viewModel.webViewController = webViewController
                viewModel.frontendPath = overlayState.currentPath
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
