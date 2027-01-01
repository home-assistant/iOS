import Shared
import SwiftUI

/// One view of one of the user's dashboards, with the ways to edit it and to read it again.
///
/// It is compared by what it is drawn from, for `equatable()`. The ways to edit it are closures,
/// which are never the same twice: made again each time the screen around the view is, they would
/// have every card of every view beside it drawn afresh on each swipe.
struct NativeDashboardPage: View, Equatable {
    /// Not observed: what of it the page depends on is given below.
    let viewModel: NativeHomeViewModel
    let urlPath: String
    /// The view as the address of its page has it.
    let viewPath: String?
    let view: HADashboardView
    /// What the dashboard has behind its views, for one that says nothing about it.
    let dashboardBackground: HADashboardBackground?
    /// The dashboard as the server stores it, which the cards are moved in.
    let stored: HADashboardValue?
    let canEdit: Bool

    init(
        viewModel: NativeHomeViewModel,
        urlPath: String,
        viewPath: String?,
        view: HADashboardView,
        dashboardBackground: HADashboardBackground?
    ) {
        self.viewModel = viewModel
        self.urlPath = urlPath
        self.viewPath = viewPath
        self.view = view
        self.dashboardBackground = dashboardBackground
        self.stored = viewModel.dashboardValues[urlPath]
        self.canEdit = viewModel.canEditDashboard(urlPath: urlPath)
    }

    nonisolated static func == (lhs: NativeDashboardPage, rhs: NativeDashboardPage) -> Bool {
        lhs.viewModel === rhs.viewModel
            && lhs.urlPath == rhs.urlPath
            && lhs.viewPath == rhs.viewPath
            && lhs.canEdit == rhs.canEdit
            && lhs.view == rhs.view
            && lhs.dashboardBackground == rhs.dashboardBackground
            && lhs.stored == rhs.stored
    }

    var body: some View {
        DashboardViewScreen(view: view, dashboardBackground: dashboardBackground)
            .environment(\.dashboardEditEntry, viewModel.editEntry(
                urlPath: urlPath,
                viewId: view.id,
                viewPath: viewPath
            ))
            .environment(\.dashboardCardMover, viewModel.cardMover(urlPath: urlPath, viewId: view.id))
            .refreshable {
                await viewModel.loadDashboard(urlPath: urlPath)
            }
    }
}

#Preview {
    NavigationStack {
        NativeDashboardPage(
            viewModel: NativeHomeViewModel(server: ServerFixture.standard),
            urlPath: "lovelace",
            viewPath: nil,
            view: DashboardPreviewFixtures.overview,
            dashboardBackground: nil
        )
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
