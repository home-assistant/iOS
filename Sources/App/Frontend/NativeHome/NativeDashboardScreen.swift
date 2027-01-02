import SFSafeSymbols
import Shared
import SwiftUI

/// One view of one of the user's own dashboards as a screen of a navigation stack: the view the
/// app is on (the stack's root), or one a tap pushed over it.
struct NativeDashboardScreen<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @ObservedObject private var configuration = NativeHomeConfiguration.shared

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
        if let dashboard, let view = viewModel.shownView(urlPath: urlPath, viewPath: viewPath) {
            // The views the dashboard has a tab for. A subview is reached from a card.
            let tabs = dashboard.views.filter { !$0.isSubview }
            let title = view.title ?? dashboard.title ?? viewModel.dashboardTitle(urlPath: urlPath) ?? ""
            // A view the app has no native version of has a tab, and no page to swipe to.
            let pages = tabs.filter(\.isNativelyDrawable)
            Group {
                if configuration.swipesBetweenViews, pages.count > 1, !view.isSubview {
                    NativeDashboardPager(
                        router: viewModel.router,
                        views: pages,
                        selection: view.id,
                        dashboardBackground: dashboard.background,
                        onSelect: { pick(viewId: $0) }
                    ) { page in
                        NativeDashboardPage(
                            viewModel: viewModel,
                            urlPath: urlPath,
                            viewPath: page.id == view.id ? viewPath : page.id,
                            view: page,
                            dashboardBackground: dashboard.background
                        )
                        .equatable()
                    }
                } else {
                    NativeDashboardPage(
                        viewModel: viewModel,
                        urlPath: urlPath,
                        viewPath: viewPath,
                        view: view,
                        dashboardBackground: dashboard.background
                    )
                    .equatable()
                }
            }
            .navigationTitle(title)
            // A pushed screen goes between the views in its place on the stack: its back button
            // leads out of the dashboard, not through the views that were looked at.
            .modifier(NativeDashboardViewPickerModifier(
                title: title,
                views: !view.isSubview ? tabs.map(DashboardViewChoice.init) : [],
                selection: view.id,
                onSelect: { pick(viewId: $0) }
            ))
            .toolbar {
                if isRoot, view.isSubview {
                    // The app opened on a subview: its way back is the view it names.
                    ToolbarItem(placement: .topBarLeading) {
                        NativeBackButton {
                            viewModel.router.move(to: view.backPath ?? "/\(urlPath)/\(tabs.first?.id ?? "0")")
                        }
                    }
                }
                barItems
                menuItem(editing: view.id)
            }
        } else if let dashboard, dashboard.views.isEmpty {
            // Nothing to draw yet: the editor is where its first view is added.
            HAEmptyStateView(
                icon: .viewDashboardOutlineIcon,
                heading: FrontendStrings.uiPanelLovelaceEditorSelectViewNoViews
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
            .navigationTitle(dashboard.title ?? viewModel.dashboardTitle(urlPath: urlPath) ?? "")
            .dashboardBarStyle()
            .toolbar {
                barItems
                menuItem(editing: nil)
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

    /// The menu at the end of the bar, with the dashboard's editor for whoever may edit it.
    ///
    /// - Parameter viewId: the view that is shown; `nil` in a dashboard with no views.
    private func menuItem(editing viewId: String?) -> NativeHomeMenuItem {
        NativeHomeMenuItem(
            viewModel: viewModel,
            editTitle: viewModel.canEditDashboard(urlPath: urlPath) ? FrontendStrings
                .uiPanelLovelaceMenuConfigureUi : nil,
            onEdit: { viewModel.edit(urlPath: urlPath, viewId: viewId, viewPath: viewPath) },
            notificationsSourceID: notificationsSourceID,
            offersAdding: true
        )
    }

    /// Goes to another view of the dashboard: the app's page changes under a root, and a pushed
    /// screen is replaced, by the address it was pushed with.
    private func pick(viewId: String) {
        if isRoot {
            viewModel.router.move(to: "/\(urlPath)/\(viewId)")
        } else {
            viewModel.router.replaceView(viewPath, with: viewId, ofDashboard: urlPath)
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
