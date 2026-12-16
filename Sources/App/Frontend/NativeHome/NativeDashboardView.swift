import SFSafeSymbols
import Shared
import SwiftUI

/// A view of one of the user's own dashboards, drawn with the app's controls in place of the web
/// page, under a navigation bar of the system's.
///
/// The frontend stays the router: choosing another view moves the frontend to it, and what is
/// drawn follows the frontend's address. A view the native renderer cannot draw is simply not
/// covered, and the frontend shows it.
struct NativeDashboardView<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel

    private let urlPath: String
    private let dashboard: LovelaceDashboard
    private let view: LovelaceView
    /// What the tab this is shown in puts in its bar.
    private let barItems: BarItems

    init(
        viewModel: NativeHomeViewModel,
        urlPath: String,
        dashboard: LovelaceDashboard,
        view: LovelaceView,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        self.viewModel = viewModel
        self.urlPath = urlPath
        self.dashboard = dashboard
        self.view = view
        self.barItems = barItems()
    }

    var body: some View {
        // The views the frontend has a tab for. A subview is reached from a card, and left by its
        // back button.
        let tabs = dashboard.views.filter { !$0.isSubview }
        let title = view.title ?? dashboard.title ?? viewModel.dashboardTitle(urlPath: urlPath) ?? ""
        NavigationStack {
            DashboardViewScreen(view: view)
                .refreshable {
                    await viewModel.loadDashboard(urlPath: urlPath)
                }
                .navigationTitle(title)
                // The frontend's row of tabs, under the bar. A bar with a large title at its
                // leading edge has no room for it, and draws its title as plain text.
                .safeAreaInset(edge: .top, spacing: .zero) {
                    if tabs.count > 1, !view.isSubview {
                        NativeDashboardViewPicker(
                            views: tabs,
                            selection: view.id,
                            onSelect: { viewModel.openFrontendPath("/\(urlPath)/\($0)") }
                        )
                    }
                }
                // A subview is a screen reached from a card: its way back leads the bar, which a
                // large title would push into the overflow menu, so its title stays small.
                .modifier(BarStyle(isSubview: view.isSubview))
                .toolbar {
                    if view.isSubview {
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                viewModel.openFrontendPath(view.backPath ?? "/\(urlPath)/\(tabs.first?.id ?? "0")")
                            } label: {
                                Image(systemSymbol: .chevronBackward)
                            }
                            .tint(.primary)
                            .accessibilityLabel(L10n.NativeHome.back)
                        }
                    }
                    barItems
                    NativeHomeMenuItem(
                        viewModel: viewModel,
                        editTitle: viewModel.canEditDashboard(urlPath: urlPath)
                            ? L10n.NativeHome.Menu.editDashboard : nil,
                        onEdit: { viewModel.editDashboard(urlPath: urlPath, viewPath: view.id) },
                        onShowWebVersion: { viewModel.showWebVersion() }
                    )
                }
        }
        .environmentObject(viewModel.context)
    }
}

private extension NativeDashboardView {
    /// A large title at the leading edge for a view of the dashboard; a small one for a subview.
    struct BarStyle: ViewModifier {
        let isSubview: Bool

        func body(content: Content) -> some View {
            if isSubview {
                content.navigationBarTitleDisplayMode(.inline)
            } else {
                content.nativeHomeBarStyle()
            }
        }
    }
}

#Preview {
    NativeDashboardView(
        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
        urlPath: "lovelace",
        dashboard: LovelaceDashboard(title: "Home", views: [DashboardPreviewFixtures.overview]),
        view: DashboardPreviewFixtures.overview
    ) {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
