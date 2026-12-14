import Shared
import UserNotifications

enum NotificationActionFailureNotifier {
    static func notification(actionTitle: String?) -> LocalNotificationDispatcher.Notification {
        let body: String
        if let actionTitle, !actionTitle.isEmpty {
            body = L10n.NotificationActionFailed.bodyWithAction(actionTitle)
        } else {
            body = L10n.NotificationActionFailed.body
        }

        return .init(
            id: .notificationActionFailed,
            title: L10n.NotificationActionFailed.title,
            body: body,
            sound: .default
        )
    }

    static func actionTitle(
        forActionIdentifier actionIdentifier: String,
        content: UNNotificationContent
    ) -> String? {
        content.userInfoPayloadActions
            .first { $0.identifier == actionIdentifier }?
            .title
    }

    static func notify(actionTitle: String?) {
        Current.notificationDispatcher.send(notification(actionTitle: actionTitle))
    }
}
