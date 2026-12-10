@testable import HomeAssistant
@testable import Shared
import Testing
import UserNotifications

struct NotificationActionFailureNotifierTests {
    private func content(userInfo: [AnyHashable: Any] = [:]) -> UNNotificationContent {
        let content = UNMutableNotificationContent()
        content.userInfo = userInfo
        return content
    }

    @Test func namesTheActionWhenItHasATitle() {
        let notification = NotificationActionFailureNotifier.notification(actionTitle: "Turn Back On")

        #expect(notification.id == .notificationActionFailed)
        #expect(notification.title == L10n.NotificationActionFailed.title)
        #expect(notification.body == L10n.NotificationActionFailed.bodyWithAction("Turn Back On"))
        #expect(notification.sound != nil)
    }

    @Test(arguments: [nil, ""])
    func fallsBackToAGenericBodyWithoutATitle(actionTitle: String?) {
        let notification = NotificationActionFailureNotifier.notification(actionTitle: actionTitle)

        #expect(notification.body == L10n.NotificationActionFailed.body)
    }

    @Test func findsTheTitleOfAnActionThePayloadCarries() {
        let content = content(userInfo: ["actions": [
            ["action": "TURN_ON_TEA", "title": "Turn Back On"],
            ["action": "IGNORE", "title": "Ignore"],
        ]])

        #expect(NotificationActionFailureNotifier.actionTitle(
            forActionIdentifier: "IGNORE",
            content: content
        ) == "Ignore")
    }

    @Test func hasNoTitleForAnUnknownAction() {
        let content = content(userInfo: ["actions": [["action": "TURN_ON_TEA", "title": "Turn Back On"]]])

        #expect(NotificationActionFailureNotifier.actionTitle(
            forActionIdentifier: "SOMETHING_ELSE",
            content: content
        ) == nil)
    }
}
