import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UserNotifications

@Suite(.sharedState)
struct NotificationActionFailureNotifierTests {
    private func content(userInfo: [AnyHashable: Any] = [:], category: String = "") -> UNNotificationContent {
        let content = UNMutableNotificationContent()
        content.userInfo = userInfo
        content.categoryIdentifier = category
        return content
    }

    private func withDatabase(_ body: (Server) throws -> Void) throws {
        let previousDatabase = Current.database
        defer { Current.database = previousDatabase }

        let database = try DatabaseQueue()
        try NotificationCategoryTable().createIfNeeded(database: database)
        Current.database = { database }
        let servers = FakeServerManager()
        try body(servers.addFake())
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

    @Test func findsTheTitleOfAnActionThePayloadCarries() throws {
        try withDatabase { server in
            let content = content(userInfo: ["actions": [
                ["action": "TURN_ON_TEA", "title": "Turn Back On"],
                ["action": "IGNORE", "title": "Ignore"],
            ]])

            #expect(NotificationActionFailureNotifier.actionTitle(
                forActionIdentifier: "IGNORE",
                content: content,
                server: server
            ) == "Ignore")
        }
    }

    @Test func findsTheTitleOfAnActionFromTheNotificationsCategory() throws {
        try withDatabase { server in
            NotificationCategory(
                identifier: "ALARM",
                name: "Alarm",
                actions: [NotificationAction(identifier: "SNOOZE", title: "Snooze")]
            ).save()

            #expect(NotificationActionFailureNotifier.actionTitle(
                forActionIdentifier: "SNOOZE",
                content: content(category: "alarm"),
                server: server
            ) == "Snooze")
        }
    }

    @Test func hasNoTitleForAnUnknownAction() throws {
        try withDatabase { server in
            let content = content(userInfo: ["actions": [["action": "TURN_ON_TEA", "title": "Turn Back On"]]])

            #expect(NotificationActionFailureNotifier.actionTitle(
                forActionIdentifier: "SOMETHING_ELSE",
                content: content,
                server: server
            ) == nil)
        }
    }
}
