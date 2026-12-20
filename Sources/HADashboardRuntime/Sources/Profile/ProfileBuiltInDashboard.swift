import Foundation

/// The dashboards the server generates on its own, by their panel, that the profile offers as the
/// default dashboard when the server has them: the frontend's `PANEL_DASHBOARDS`, in its order.
public enum ProfileBuiltInDashboard: String, CaseIterable, Hashable, Sendable {
    case home
    case light
    case security
    case climate
    case energy
    case maintenance
}
