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
    /// The view chosen in the bar, which is ahead of the one drawn until the frontend has moved.
    @State private var selection: String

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
        self._selection = State(initialValue: view.id)
    }

    /// The most views a segmented control in the bar has room for on a phone.
    private var segmentLimit: Int { 3 }

    var body: some View {
        // The views the frontend has a tab for. A subview is reached from a card, and left by its
        // back button.
        let tabs = dashboard.views.filter { !$0.isSubview }
        NavigationStack {
            DashboardViewScreen(view: view)
                .refreshable {
                    await viewModel.loadDashboard(urlPath: urlPath)
                }
                .navigationTitle(view.title ?? dashboard.title ?? viewModel.dashboardTitle(urlPath: urlPath) ?? "")
                .navigationBarTitleDisplayMode(.inline)
                // The frontend's row of tabs: a segmented control in the bar for the few views most
                // dashboards have, and the title's menu for more than fit one.
                .modifier(TitleMenu(
                    tabs: tabs.count > segmentLimit ? tabs : [],
                    selection: view.id,
                    onSelect: { viewModel.openFrontendPath("/\(urlPath)/\($0)") }
                ))
                .toolbar {
                    if !view.isSubview, (2 ... segmentLimit).contains(tabs.count) {
                        ToolbarItem(placement: .principal) {
                            Picker(dashboard.title ?? "", selection: $selection) {
                                ForEach(tabs) { tab in
                                    Text(tab.title ?? tab.id).tag(tab.id)
                                }
                            }
                            .pickerStyle(.segmented)
                            .fixedSize()
                        }
                    }
                    if view.isSubview {
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                viewModel.openFrontendPath(view.backPath ?? "/\(urlPath)/\(tabs.first?.id ?? "0")")
                            } label: {
                                Image(systemSymbol: .chevronBackward)
                            }
                            .accessibilityLabel(L10n.NativeHome.back)
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        NativeHomeActionsMenu(
                            viewModel: viewModel,
                            editTitle: viewModel.canEditDashboard(urlPath: urlPath)
                                ? L10n.NativeHome.Menu.editDashboard : nil,
                            onEdit: { viewModel.editDashboard(urlPath: urlPath, viewPath: view.id) },
                            onShowWebVersion: { viewModel.showWebVersion() }
                        )
                    }
                    barItems
                }
        }
        .environmentObject(viewModel.context)
        .onChange(of: selection) { selection in
            if selection != view.id {
                viewModel.openFrontendPath("/\(urlPath)/\(selection)")
            }
        }
        // The frontend moved on its own, by a card or a link: the bar follows it.
        .onChange(of: view.id) { viewId in
            selection = viewId
        }
    }
}

private extension NativeDashboardView {
    /// The views of a dashboard as the menu of its title. With no views there is no menu, and no
    /// chevron beside the title to promise one.
    struct TitleMenu: ViewModifier {
        let tabs: [LovelaceView]
        let selection: String
        let onSelect: (String) -> Void

        func body(content: Content) -> some View {
            if tabs.isEmpty {
                content
            } else {
                content.toolbarTitleMenu {
                    ForEach(tabs) { tab in
                        Button {
                            onSelect(tab.id)
                        } label: {
                            if tab.id == selection {
                                Label(tab.title ?? tab.id, systemSymbol: .checkmark)
                            } else {
                                Text(tab.title ?? tab.id)
                            }
                        }
                    }
                }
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
