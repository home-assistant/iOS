import Foundation
import HAKit
@testable import HomeAssistant
import Testing

struct PersistentNotificationsMessageTests {
    @Test("Snapshots replace, changes merge, removals subtract")
    func applyChanges() throws {
        let current = try PersistentNotificationsMessage(data: .dictionary([
            "type": "current",
            "notifications": ["a": [:], "b": [:]],
        ]))
        var ids = current.apply(to: ["stale"])
        #expect(ids == ["a", "b"])

        let added = try PersistentNotificationsMessage(data: .dictionary([
            "type": "added",
            "notifications": ["c": [:]],
        ]))
        ids = added.apply(to: ids)
        #expect(ids == ["a", "b", "c"])

        let removed = try PersistentNotificationsMessage(data: .dictionary([
            "type": "removed",
            "notifications": ["a": [:]],
        ]))
        ids = removed.apply(to: ids)
        #expect(ids == ["b", "c"])
    }

    @Test("A decoded change keeps the notifications themselves, for the screen that lists them")
    func decodedChangeKeepsItsContent() throws {
        let added = try PersistentNotificationsMessage(data: .dictionary([
            "type": "added",
            "notifications": ["a": ["notification_id": "a", "title": "Backup", "message": "Done"]],
        ]))

        #expect(added.content["type"]?.stringValue == "added")
        #expect(added.content["notifications"]?["a"]?["message"]?.stringValue == "Done")
        #expect(PersistentNotificationsMessage(type: .removed, notificationIds: ["a"]).content == .null)
    }

    @Test("A change built in place applies like a decoded one")
    func changeBuiltInPlace() {
        let removed = PersistentNotificationsMessage(type: .removed, notificationIds: ["a"])

        #expect(removed.type == .removed)
        #expect(removed.notificationIds == ["a"])
        #expect(removed.apply(to: ["a", "b"]) == ["b"])
    }

    @Test("Unknown change types decode and leave the notifications alone")
    func unknownType() throws {
        let message = try PersistentNotificationsMessage(data: .dictionary([
            "type": "bogus",
            "notifications": ["a": [:]],
        ]))
        #expect(message.type == .unknown)
        #expect(message.apply(to: ["b"]) == ["b"])
    }

    @Test("Sidebar user data decodes its envelope and tolerates a null value")
    func sidebarUserData() throws {
        let data = try FrontendSidebarUserData(data: .dictionary([
            "value": ["panelOrder": ["map", "energy"], "hiddenPanels": ["logbook"]],
        ]))
        #expect(data.panelOrder == ["map", "energy"])
        #expect(data.hiddenPanels == ["logbook"])

        let empty = try FrontendSidebarUserData(data: .dictionary(["value": NSNull()]))
        #expect(empty == FrontendSidebarUserData())
        #expect(empty.panelOrder == nil)

        let core = try FrontendDefaultPanelData(data: .dictionary(["value": ["default_panel": "map"]]))
        #expect(core.defaultPanel == "map")
    }
}
