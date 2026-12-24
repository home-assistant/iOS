import HADashboardPanelsKit
import HADashboardUIKit
import Shared

/// The native home hosts the editor of the user's dashboards: what it reads and saves goes to its
/// server, and what it changed is drawn once it closes.
extension NativeHomeViewModel: DashboardEditorHost {
    /// The stored configuration of a dashboard, untouched. Only an administrator edits one.
    func rawDashboardConfiguration(urlPath: String?) async -> Result<Any, DashboardPanelError> {
        guard isAdmin else {
            return .failure(DashboardPanelError(message: nil))
        }
        return await serverClient.rawDashboardConfiguration(urlPath: urlPath)
    }

    /// Opens the editor of one of the user's dashboards on the view that is shown.
    ///
    /// - Parameters:
    ///   - viewId: the view that is shown; `nil` in a dashboard with no views.
    ///   - viewPath: the view the page's address names, which is another one than is shown when the
    ///     dashboard no longer has it; `nil` when it names the dashboard alone.
    func edit(urlPath: String, viewId: String?, viewPath: String?) {
        guard canEditDashboard(urlPath: urlPath) else {
            return
        }
        // The dashboard keeps every view it stores, in the order it stores them: a view's place
        // here is its place there.
        let index = userDashboards[urlPath]?.views.firstIndex { $0.id == viewId } ?? 0
        router.editedDashboard = NativeHomeEditedDashboard(
            urlPath: urlPath,
            viewIndex: index,
            viewId: viewId,
            viewPath: viewPath
        )
    }

    /// The editor closed: its dashboard is drawn as it is stored now, on the view the editor was
    /// left on, which may be another one than it was opened on, or the same one renamed.
    func finishEditing(_ edited: NativeHomeEditedDashboard, onViewAt index: Int) async {
        await rereadDashboard(urlPath: edited.urlPath)
        guard let views = userDashboards[edited.urlPath]?.views,
              views.indices.contains(index),
              views[index].id != edited.viewId,
              userView(urlPath: edited.urlPath, viewPath: views[index].id) != nil else {
            return
        }
        router.replaceView(edited.viewPath, with: views[index].id, ofDashboard: edited.urlPath)
    }
}
