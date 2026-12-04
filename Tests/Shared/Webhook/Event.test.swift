import Foundation
@testable import Shared
import Testing

struct EventTests {
    @Test func readsTheEventFields() {
        let fired = Date(timeIntervalSince1970: 1_700_000_000)
        let event = Event([
            "data": ["entity_id": "light.kitchen"],
            "event_type": "state_changed",
            "time_fired": fired,
            "origin": "LOCAL",
        ])

        #expect(event.Data["entity_id"] as? String == "light.kitchen")
        #expect(event.EventType == "state_changed")
        #expect(event.TimeFired == fired)
        #expect(event.Origin == "LOCAL")
    }

    @Test func missingDataIsEmpty() {
        let event = Event(["event_type": "ping", "time_fired": Date(), "origin": "REMOTE"])
        #expect(event.Data.isEmpty)
    }
}
