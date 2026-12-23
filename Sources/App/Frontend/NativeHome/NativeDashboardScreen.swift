import SFSafeSymbols
import Shared
import SwiftUI

/// One view of one of the user's own dashboards as a screen of a navigation stack: the view the
/// app is on (the stack's root), or one a tap pushed over it.
struct NativeDashboardScreen<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel

    private let urlPath: String
    /// The view's path or index; `nil` for the dashboard's first view.
    private let viewPath: String?
    private let isRoot: Bool
    private let barItems: BarItems
    /// What this screen's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    init(
        viewModel: NativeHomeViewModel,
        urlPath: String,
        viewPath: String?,
        isRoot: Bool,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        self.viewModel = viewModel
        self.urlPath = urlPath
        self.viewPath = viewPath
        self.isRoot = isRoot
        self.barItems = barItems()
    }

    var body: some View {
        let dashboard = viewModel.userDashboards[urlPath]
        if let dashboard, let view = viewModel.userView(urlPath: urlPath, viewPath: viewPath) {
            // The views the dashboard has a tab for. A subview is reached from a card.
            let tabs = dashboard.views.filter { !$0.isSubview }
            let title = view.title ?? dashboard.title ?? viewModel.dashboardTitle(urlPath: urlPath) ?? ""
            DashboardViewScreen(view: view, dashboardBackground: dashboard.background)
                .refreshable {
                    await viewModel.loadDashboard(urlPath: urlPath)
                }
                .navigationTitle(title)
                // Going between the views is the root's business: a pushed screen is one view, and
                // the stack's own back button leads its bar.
                .modifier(NativeDashboardViewPickerModifier(
                    title: title,
                    views: isRoot && !view.isSubview ? tabs.map(DashboardViewChoice.init) : [],
                    selection: view.id,
                    onSelect: { viewModel.router.move(to: "/\(urlPath)/\($0)") }
                ))
                .toolbar {
                    if isRoot, view.isSubview {
                        // The app opened on a subview: its way back is the view it names.
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                viewModel.router.move(to: view.backPath ?? "/\(urlPath)/\(tabs.first?.id ?? "0")")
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
                        onEdit: { viewModel.edit() },
                        notificationsSourceID: notificationsSourceID
                    )
                }
        } else {
            // A dashboard a tap led to before it was read.
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                .task {
                    await viewModel.loadDashboard(urlPath: urlPath)
                }
        }
    }
}

#Preview {
    NavigationStack {
        NativeDashboardScreen(
            viewModel: NativeHomeViewModel(server: ServerFixture.standard),
            urlPath: "lovelace",
            viewPath: nil,
            isRoot: true
        ) {
            ToolbarItem(placement: .topBarTrailing) {
                Image(systemSymbol: .bell)
            }
        }
    }
}
