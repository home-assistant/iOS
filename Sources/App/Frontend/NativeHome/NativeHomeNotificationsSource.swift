import Combine
import HADashboardUIKit

/// Where the notifications' screen gets a server's notifications, and who it tells what to do
/// with them: the native home, or the tab bar over the web frontend.
@MainActor
protocol NativeHomeNotificationsSource: ObservableObject {
    /// The server's notifications to its users, the newest first.
    var notifications: [NativeHomeNotification] { get }
    /// What reaches the server for them.
    var serverClient: DashboardServerClient { get }
}

extension NativeHomeNotificationsSource {
    /// Dismisses one of the server's notifications. It leaves the list when the server says so.
    func dismiss(_ notification: NativeHomeNotification) {
        serverClient.perform(HADashboardServiceCall(
            domain: NativeHomeNotificationAction.domain,
            service: NativeHomeNotificationAction.dismiss.rawValue,
            data: ["notification_id": .string(notification.id)]
        ))
    }

    /// Dismisses every notification of the server.
    func dismissAllNotifications() {
        serverClient.perform(HADashboardServiceCall(
            domain: NativeHomeNotificationAction.domain,
            service: NativeHomeNotificationAction.dismissAll.rawValue
        ))
    }

    /// What fetches the pictures the notifications' messages show.
    var notificationPictures: NativeHomeMarkdownPictures {
        let client = serverClient
        return NativeHomeMarkdownPictures { path in
            await client.imageData(for: .serverPath(path))
        }
    }
}
