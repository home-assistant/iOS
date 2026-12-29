import HADashboardPanelsKit
import HADashboardUIKit
import Shared

/// What a long press on a dashboard's card leads to, for whoever may edit the dashboard.
extension NativeHomeViewModel {
    /// The way to the editor of a view of the home dashboard in a card's menu; `nil` where the view
    /// has no editor, or for who may not use it.
    func editEntry(forViewPath viewPath: String) -> DashboardEditEntry? {
        guard let title = editTitle(forViewPath: viewPath) else {
            return nil
        }
        return DashboardEditEntry(title: title) { [weak self] in
            self?.edit(viewPath: viewPath)
        }
    }

    /// The way to the editor of one of the user's dashboards in a card's menu; `nil` for who may not
    /// edit it.
    ///
    /// - Parameters:
    ///   - viewId: the view that is shown.
    ///   - viewPath: the view the page's address names, `nil` when it names the dashboard alone.
    func editEntry(urlPath: String, viewId: String, viewPath: String?) -> DashboardEditEntry? {
        guard canEditDashboard(urlPath: urlPath) else {
            return nil
        }
        return DashboardEditEntry(title: FrontendStrings.uiPanelLovelaceMenuConfigureUi) { [weak self] in
            self?.edit(urlPath: urlPath, viewId: viewId, viewPath: viewPath)
        }
    }

    /// Moves a view's cards as they are dragged to each other's places; `nil` for who may not edit
    /// the dashboard.
    func cardMover(urlPath: String, viewId: String) -> DashboardCardMover? {
        // The dashboard keeps every view it stores, in the order it stores them.
        guard canEditDashboard(urlPath: urlPath),
              let stored = dashboardValues[urlPath],
              let index = userDashboards[urlPath]?.views.firstIndex(where: { $0.id == viewId }) else {
            return nil
        }
        return DashboardCardMover(
            host: self,
            server: server.identifier.rawValue,
            urlPath: DashboardEditorAddress.urlPath(of: urlPath),
            viewIndex: index,
            drawn: stored,
            queue: Self.cardMoves
        ) {
            // A card that moved is drawn in its new place as it is saved.
            self.context.feedback(.failure)
            await self.rereadDashboard(urlPath: urlPath)
        }
    }
}
