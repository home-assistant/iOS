/// A vertical tab of the watch's home screen.
enum WatchHomeTab: Hashable {
    /// What the user put on the home screen.
    case items
    /// A server's home dashboard.
    case homeDashboard(serverId: String)
}
