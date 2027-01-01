import HADashboardUIKit

extension DashboardPanelsPreviewHost: DashboardEditorHost {
    public func rawDashboardConfiguration(urlPath: String?) async -> Result<Any, DashboardPanelError> {
        dashboardsServer.answer(.dashboardConfig(urlPath: urlPath, force: true)).map(\.anyValue)
    }
}
