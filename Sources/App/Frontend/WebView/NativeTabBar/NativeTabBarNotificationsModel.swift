import Combine

/// The server's notifications for the app's own screen that lists them, where the tabs show the
/// web frontend: the ones the bell counts, which the list of pages follows, and what dismisses them.
///
/// The native home needs none: it follows its server itself.
@MainActor
final class NativeTabBarNotificationsModel: ObservableObject, NativeHomeNotificationsSource {
    @Published private(set) var notifications: [NativeHomeNotification] = []
    let serverClient: DashboardServerClient

    init(sidebar: MacSidebarViewModel) {
        self.serverClient = DashboardServerClient(server: sidebar.server)
        sidebar.$notifications.assign(to: &$notifications)
    }
}
