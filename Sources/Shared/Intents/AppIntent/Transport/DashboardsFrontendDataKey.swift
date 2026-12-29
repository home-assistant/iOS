import Foundation

/// The keys the frontend keeps its own data under (`frontend/get_system_data`,
/// `frontend/get_user_data` and their saves) that the dashboards' pages read and save.
///
/// These are the only keys ``DashboardsAppIntent`` reads or saves under.
public enum DashboardsFrontendDataKey: String, CaseIterable, Sendable {
    /// The dashboard that is opened on (`default_panel`).
    case core
    /// The user's sidebar: its order and what is hidden from it.
    case sidebar
    /// What the energy dashboard hides, for everyone or for the user.
    case energy

    /// What is kept for everyone.
    public static let everyone: Set<DashboardsFrontendDataKey> = [.core, .energy]
    /// What is kept for the user.
    public static let user: Set<DashboardsFrontendDataKey> = [.core, .sidebar, .energy]
}
