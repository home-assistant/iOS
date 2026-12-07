import Foundation
@testable import Shared
import Testing

@Suite("Webhook persisted on a task")
struct WebhookPersistedTests {
    @Test("A request carrying nulls survives the round trip through the task")
    func nullsRoundTripThroughTheTask() throws {
        let payload: [String: Any] = [
            "unique_id": "activity",
            "device_class": NSNull(),
            "attributes": ["types": ["walking", NSNull()] as [Any]],
        ]
        let url = try #require(URL(string: "https://example.com"))
        let task = URLSession.shared.dataTask(with: url)
        task.webhookPersisted = WebhookPersisted(
            server: Identifier<Server>(rawValue: "server"),
            request: WebhookRequest(type: "register_sensor", data: payload),
            identifier: WebhookResponseIdentifier(rawValue: "unhandled")
        )

        let restored = try #require(task.webhookPersisted)
        let data = try #require(restored.request.data as? [String: Any])

        #expect(restored.request.type == "register_sensor")
        #expect(restored.server.rawValue == "server")
        #expect(data["unique_id"] as? String == "activity")
        #expect(data["device_class"] is NSNull)

        let attributes = try #require(data["attributes"] as? [String: Any])
        let types = try #require(attributes["types"] as? [Any])
        #expect(types.count == 2)
        #expect(types.first as? String == "walking")
        #expect(types.last is NSNull)
    }
}
