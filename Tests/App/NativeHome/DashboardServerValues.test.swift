import Foundation
import HADashboardKit
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import Testing

/// How the dashboards read what the server sends, write what they send back, describe entities
/// with the app's icons, and let go of their subscriptions.
struct DashboardServerValuesTests {
    // MARK: - Replies

    @Test func aWebSocketReplyIsReadWhateverItsShape() {
        #expect(HADashboardValue(data: HAData(value: ["on": true])) == ["on": true])
        #expect(HADashboardValue(data: HAData(value: [["id": 1], "two"])) == [["id": 1], "two"])
        #expect(HADashboardValue(data: .primitive(3)) == 3)
        #expect(HADashboardValue(data: .empty) == .null)
    }

    @Test func jsonTextIsReadOrNil() {
        #expect(HADashboardValue(jsonText: #"{"a":[1,"b"]}"#) == ["a": [1, "b"]])
        #expect(HADashboardValue(jsonText: "null") == .null)
        #expect(HADashboardValue(jsonText: "{not json") == nil)
        #expect(HADashboardValue(jsonText: nil) == nil)
    }

    @Test func aReplyIsReadOrNull() async {
        let read = await HADashboardValue.reading(reply: #"{"a":[1,"b"]}"#)
        #expect(read == ["a": [1, "b"]])
        for unreadable in [nil, "{not json"] {
            let value = await HADashboardValue.reading(reply: unreadable)
            #expect(value == .null)
        }
    }

    /// Reading a long reply on the main actor stops the animation of the page that asked for it.
    @MainActor
    @Test func aReplyIsReadAwayFromTheMainActor() async {
        let isOnMainThread = await HADashboardValue.reading(reply: "") { _ in .bool(Thread.isMainThread) }
        #expect(isOnMainThread == false)
    }

    @Test func aValueIsWrittenAsJSONTextWhenItCanBe() throws {
        let text = try #require(HADashboardValue.object(["name": "Desk", "on": true]).jsonText)
        #expect(HADashboardValue(jsonText: text) == ["name": "Desk", "on": true])
        // A lone value or a number JSON has no way to write is not a JSON document.
        #expect(HADashboardValue.string("Desk").jsonText == nil)
        #expect(HADashboardValue.object(["precision": .number(.nan)]).jsonText == nil)
    }

    // MARK: - Icons

    @Test func anEntityIsDrawnWithTheAppsIcons() throws {
        let icons = DashboardComponentIcons()
        let describer = DashboardEntityDescriber.app(icons: icons)
        let entity = try HAEntity(
            entityId: "light.desk",
            state: "on",
            lastChanged: Date(),
            lastUpdated: Date(),
            attributes: ["icon": "mdi:desk-lamp"],
            context: .init(id: "", userId: "", parentId: "")
        )
        #expect(describer.icon(entity) == entity.getMDI(componentIcons: nil))
        #expect(describer.domainIcon(.lock) == Domain.lock.icon())
        #expect(DashboardIconNames.normalize("mdi:desk-lamp") == "mdi:desk-lamp".normalizingIconString)
    }

    // MARK: - Subscriptions

    @Test func aDashboardsSubscriptionsAreCancelledTogether() {
        var cancelled: [String] = []
        let subscriptions = DashboardSubscriptions()
        subscriptions.add(HAMockCancellable { cancelled.append("forecast") })
        subscriptions.add(nil)
        subscriptions.add(HAMockCancellable { cancelled.append("todo") })
        subscriptions.cancelAll()
        #expect(cancelled == ["forecast", "todo"])
        // Cancelled once: they are let go of.
        subscriptions.cancelAll()
        #expect(cancelled == ["forecast", "todo"])
    }

    @Test func aDashboardsSubscriptionsEndWithIt() {
        var cancelled = 0
        var subscriptions: DashboardSubscriptions? = DashboardSubscriptions()
        subscriptions?.add(HAMockCancellable { cancelled += 1 })
        #expect(cancelled == 0)
        subscriptions = nil
        #expect(cancelled == 1)
    }
}
