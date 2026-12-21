import Foundation
import HADashboardUIKit
@testable import HomeAssistant
import Testing

/// The server's notifications as its subscription tells them, against the frontend's
/// `NotificationStream`.
struct NativeHomeNotificationStreamTests {
    private func message(_ type: String, _ notifications: [String: [String: Any]]) -> HADashboardValue {
        HADashboardValue(any: ["type": type, "notifications": notifications] as [String: Any])
    }

    private func notification(_ id: String, at time: String, title: String? = "Title") -> [String: Any] {
        var fields: [String: Any] = ["notification_id": id, "message": "Message \(id)", "created_at": time]
        fields["title"] = title ?? NSNull()
        return fields
    }

    @Test func whatThereIsComesFirstNewestOnTop() {
        var stream = NativeHomeNotificationStream()
        let all = stream.apply(message("current", [
            "a": notification("a", at: "2026-12-17T08:00:00+00:00"),
            "b": notification("b", at: "2026-12-17T09:00:00.123456+00:00"),
        ]))
        #expect(all.map(\.id) == ["b", "a"])
        #expect(all.first?.message == "Message b")
        #expect(all.first?.createdAt != nil)
    }

    @Test func notificationsComeChangeAndGo() {
        var stream = NativeHomeNotificationStream()
        _ = stream.apply(message("current", ["a": notification("a", at: "2026-12-17T08:00:00+00:00")]))
        var all = stream.apply(message("added", ["b": notification("b", at: "2026-12-17T09:00:00+00:00")]))
        #expect(all.map(\.id) == ["b", "a"])

        all = stream.apply(message("updated", [
            "a": notification("a", at: "2026-12-17T10:00:00+00:00", title: "Changed"),
        ]))
        #expect(all.map(\.id) == ["a", "b"])
        #expect(all.first?.title == "Changed")

        all = stream.apply(message("removed", ["b": notification("b", at: "2026-12-17T09:00:00+00:00")]))
        #expect(all.map(\.id) == ["a"])
    }

    @Test func aNotificationWithoutATitleHasNone() throws {
        let fields = notification("a", at: "2026-12-17T08:00:00+00:00", title: nil)
        let read = try #require(NativeHomeNotification(HADashboardValue(any: fields)))
        #expect(read.title == nil)
        #expect(NativeHomeNotification(HADashboardValue(any: ["message": "no id"] as [String: Any])) == nil)
    }

    @Test func theVocabularyIsTheServers() {
        #expect(NativeHomeNotificationUpdate.allCases.map(\.rawValue) == ["current", "added", "updated", "removed"])
        #expect(NativeHomeNotificationAction.allCases.map(\.rawValue) == ["dismiss", "dismiss_all"])
        #expect(NativeHomeNotificationAction.domain == "persistent_notification")
    }

    /// A reconnection starts the subscription again with what there is: a notification dismissed
    /// while the app was not connected is gone.
    @Test func whatThereIsReplacesWhatWasKept() {
        var stream = NativeHomeNotificationStream()
        _ = stream.apply(message("current", [
            "a": notification("a", at: "2026-12-17T08:00:00+00:00"),
            "b": notification("b", at: "2026-12-17T09:00:00+00:00"),
        ]))

        let all = stream.apply(message("current", ["b": notification("b", at: "2026-12-17T09:00:00+00:00")]))

        #expect(all.map(\.id) == ["b"])
        #expect(stream.sorted.map(\.id) == ["b"])
    }
}
