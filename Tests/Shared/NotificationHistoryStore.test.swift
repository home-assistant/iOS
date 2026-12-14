@testable import Shared
import UserNotifications
import XCTest

class NotificationHistoryStoreTests: XCTestCase {
    var store: NotificationHistoryStore!
    /// The app group container is shared by every process on the simulator, and `Tests-Unit` runs
    /// classes in several of them at once, some recording into the real history
    /// (`LocalPushManager`). Each test keeps its history in a file nothing else writes to.
    private var historyFile: URL!

    override func setUp() {
        super.setUp()
        historyFile = FileManager.default.temporaryDirectory
            .appendingPathComponent("notificationHistory-\(UUID().uuidString).json")
        store = NotificationHistoryStore(fileURL: historyFile)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: historyFile)
        store = nil
        historyFile = nil
        super.tearDown()
    }

    func testStartsEmpty() {
        XCTAssertEqual(0, store.getEntries().count)
    }

    func testRecordsEntry() {
        store.record(NotificationHistoryEntry(kind: .remote, title: "Hello", body: "World"))
        let entries = store.getEntries()
        XCTAssertEqual(1, entries.count)
        XCTAssertEqual(entries.first?.kind, .remote)
        XCTAssertEqual(entries.first?.title, "Hello")
        XCTAssertEqual(entries.first?.body, "World")
    }

    func testRecordsLiveActivityLocalKind() {
        store.record(NotificationHistoryEntry(kind: .liveActivityLocal, title: "Laundry"))
        XCTAssertEqual(store.getEntries().first?.kind, .liveActivityLocal)
    }

    func testEntryWrittenCorrectly() {
        let previousDate = Current.date
        defer { Current.date = previousDate }
        let date = Date()
        Current.date = { date }
        store.record(NotificationHistoryEntry(kind: .local, title: "Yo"))
        let retrieved = store.getEntries().first
        XCTAssertEqual(retrieved?.title, "Yo")
        XCTAssertEqual(retrieved?.kind, .local)
        XCTAssertEqual(retrieved?.date.ISO8601Format(), date.ISO8601Format())
    }

    func testCanClearEntries() {
        store.record(NotificationHistoryEntry(kind: .local))
        XCTAssertTrue(store.getEntries().count != 0)
        store.clearAllEntries()
        XCTAssertEqual(0, store.getEntries().count)
    }

    func testCapsToLimitDroppingOldest() {
        let total = NotificationHistoryStore.entriesCacheLimit + 5
        for index in 0 ..< total {
            store.record(NotificationHistoryEntry(id: "id-\(index)", kind: .remote, title: "n\(index)"))
        }
        let entries = store.getEntries()
        XCTAssertEqual(entries.count, NotificationHistoryStore.entriesCacheLimit)
        XCTAssertNil(entries.first { $0.id == "id-0" })
        XCTAssertNotNil(entries.first { $0.id == "id-\(total - 1)" })
    }

    func testInitFromContentExtractsFieldsAndRedactsConfirmID() {
        let content = UNMutableNotificationContent()
        content.title = "Title"
        content.subtitle = "Sub"
        content.body = "Body"
        content.userInfo = [
            "aps": ["alert": ["body": "Body"]],
            "hass_confirm_id": "secret-confirm-token",
            "tag": "abc",
            "homeassistant": ["webhook_id": "secret-nested-hook", "command": "show"],
        ]
        let entry = NotificationHistoryEntry(content: content, kind: .remote)
        XCTAssertEqual(entry.title, "Title")
        XCTAssertEqual(entry.subtitle, "Sub")
        XCTAssertEqual(entry.body, "Body")
        let payload = entry.payloadJSON ?? ""
        XCTAssertTrue(payload.contains("tag"))
        XCTAssertFalse(payload.contains("hass_confirm_id"))
        XCTAssertFalse(payload.contains("secret-confirm-token"))
        XCTAssertFalse(payload.contains("webhook_id"), "nested webhook_id must be redacted")
        XCTAssertFalse(payload.contains("secret-nested-hook"))
    }

    func testBodyFallsBackToApsAlertString() {
        let content = UNMutableNotificationContent()
        content.userInfo = ["aps": ["alert": "Hello world"]]
        let entry = NotificationHistoryEntry(content: content, kind: .remote)
        XCTAssertEqual(entry.body, "Hello world")
    }

    func testDisplayTitleFallsBackToBody() {
        let entry = NotificationHistoryEntry(kind: .local, title: nil, body: "Only body")
        XCTAssertEqual(entry.displayTitle, "Only body")
    }

    func testDisplayTitleFallsBackToSubtitleThenPlaceholder() {
        XCTAssertEqual(
            NotificationHistoryEntry(kind: .local, title: "", body: "").displayTitle,
            L10n.SettingsDetails.Notifications.History.noContent
        )
        XCTAssertEqual(NotificationHistoryEntry(kind: .local, subtitle: "Only subtitle").displayTitle, "Only subtitle")
    }

    func testBodyFallsBackToApsAlertDictionaryBody() {
        let content = UNMutableNotificationContent()
        content.userInfo = ["aps": ["alert": ["title": "T", "body": "From alert"]]]
        XCTAssertEqual(NotificationHistoryEntry(content: content, kind: .remote).body, "From alert")

        let withoutAlert = UNMutableNotificationContent()
        withoutAlert.userInfo = ["aps": ["badge": 1]]
        XCTAssertNil(NotificationHistoryEntry(content: withoutAlert, kind: .remote).body)
    }

    func testPayloadKeepsOnlyJSONSafeValues() throws {
        let date = Date(timeIntervalSince1970: 0)
        let content = UNMutableNotificationContent()
        content.userInfo = [
            "list": ["a", NSNull(), 2],
            "nothing": NSNull(),
            "when": date,
        ]
        let entry = NotificationHistoryEntry(content: content, kind: .local)
        let json = try XCTUnwrap(entry.payloadJSON)
        let decoded = try XCTUnwrap(
            JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any]
        )
        XCTAssertEqual(decoded["list"] as? [AnyHashable], ["a", 2])
        XCTAssertNil(decoded["nothing"])
        XCTAssertEqual(decoded["when"] as? String, String(describing: date))
    }

    func testEmptyUserInfoHasNoPayload() {
        XCTAssertNil(NotificationHistoryEntry.payloadJSONString(from: [:]))
    }

    func testUnreadableHistoryReadsAsEmpty() throws {
        try Data("not json".utf8).write(to: historyFile)
        XCTAssertEqual(store.getEntries(), [])
    }
}
