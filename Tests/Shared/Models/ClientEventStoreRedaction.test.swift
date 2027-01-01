import Foundation
@testable import Shared
import SharedTesting
import Testing

/// The client events are exported with the logs and read in the event log: where logs are redacted,
/// an event is stored without what is personal in it.
@Suite(.isolatedEnvironment)
struct ClientEventStoreRedactionTests {
    private func temporaryFile() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("client-events-\(UUID().uuidString).json")
    }

    private func locationEvent() -> ClientEvent {
        ClientEvent(
            text: "Updated location <+52.35999800,+4.88521900>",
            type: .locationUpdate,
            payload: ["gps": [52.359998, 4.885219], "start_ssid": "Morgan Family", "battery": 100]
        )
    }

    @Test func anEventIsStoredWithoutWhatIsPersonal() throws {
        let file = temporaryFile()
        defer { try? FileManager.default.removeItem(at: file) }
        let store = ClientEventStore(fileURL: file, redactsEvents: true)

        store.addEvent(locationEvent())

        let stored = try #require(store.getEvents().first)
        let payload = stored.jsonPayloadJSONObject()
        #expect(stored.text == "Updated location <coordinates>")
        #expect(payload["gps"] as? String == "<coordinates>")
        #expect(payload["start_ssid"] as? String == "<SSID>")
        #expect(payload["battery"] as? Int == 100)
        // The file itself holds none of it either: it is exported as it is.
        let contents = try String(contentsOf: file, encoding: .utf8)
        #expect(!contents.contains("4.885219"))
        #expect(!contents.contains("Morgan"))
    }

    @Test func whereLogsAreNotRedactedAnEventIsStoredAsItIs() throws {
        let file = temporaryFile()
        defer { try? FileManager.default.removeItem(at: file) }
        let store = ClientEventStore(fileURL: file, redactsEvents: false)

        store.addEvent(locationEvent())

        let stored = try #require(store.getEvents().first)
        #expect(stored.text == "Updated location <+52.35999800,+4.88521900>")
        #expect(stored.jsonPayloadJSONObject()["start_ssid"] as? String == "Morgan Family")
    }

    #if DEBUG
    @Test func aDebugBuildsStoreKeepsEventsAsTheyAre() throws {
        let file = temporaryFile()
        defer { try? FileManager.default.removeItem(at: file) }
        let store = ClientEventStore(fileURL: file)

        store.addEvent(locationEvent())

        let stored = try #require(store.getEvents().first)
        #expect(stored.jsonPayloadJSONObject()["start_ssid"] as? String == "Morgan Family")
    }
    #endif
}
