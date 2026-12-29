import Foundation

/// The server's built-in pages the app draws itself, by the panel each is served under.
enum NativeHomePanel: String, CaseIterable {
    case energy
    /// The map, which was a panel before it became a dashboard.
    case map
    /// The to-do lists.
    case todo
    case calendar
    case mediaBrowser = "media-browser"
    /// The user's profile, as `ProfileSection.panel` names it.
    case profile

    /// Where the panel's address leads.
    var location: NativeDashboardLocation {
        switch self {
        case .energy: .energy
        case .map: .map
        case .todo: .todo
        case .calendar: .calendar
        case .mediaBrowser: .mediaBrowser
        case .profile: .profile
        }
    }
}
