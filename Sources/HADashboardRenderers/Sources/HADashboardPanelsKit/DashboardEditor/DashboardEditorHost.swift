import HADashboardUIKit

/// What the dashboard editor needs from the app beyond ``DashboardDashboardsHost``, which saves
/// (``DashboardsServerRequest/saveDashboardConfig(urlPath:config:)``) and lists the dashboards, and
/// ``DashboardPanelsHost/events(ofType:)``, which it follows `lovelace_updated` with.
@MainActor
public protocol DashboardEditorHost: DashboardDashboardsHost {
    /// The configuration the server keeps for a dashboard, read afresh (`lovelace/config` with `force`)
    /// and exactly as it answered: what `JSONSerialization` makes of it, an `NSNull` for every `null`.
    ///
    /// The other requests answer with a `HADashboardValue`, which drops the keys whose value is null.
    /// Saving replaces the whole dashboard, so a key lost on the way here is lost on the server.
    ///
    /// - Parameter urlPath: the dashboard's address, `nil` for the overview.
    func rawDashboardConfiguration(urlPath: String?) async -> Result<Any, DashboardPanelError>
}
