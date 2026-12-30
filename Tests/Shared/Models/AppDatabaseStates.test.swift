import HAKit
@testable import Shared
import Testing

struct AppDatabaseStatesTests {
    private func state(_ id: String, attributes: [String: Any] = [:]) -> HAData {
        .dictionary([
            "entity_id": id,
            "state": "on",
            "attributes": attributes,
            "last_changed": "2026-01-01T00:00:00+00:00",
            "last_updated": "2026-01-02T00:00:00+00:00",
            "context": ["id": "ctx"],
        ])
    }

    @Test func indexesDisplayFieldsWithoutRequiringTimestampsOrContext() throws {
        let states = try AppDatabaseStates(data: .array([
            .dictionary([
                "entity_id": "sensor.kitchen",
                "state": "23",
                "attributes": [
                    "friendly_name": "Kitchen",
                    "device_class": "temperature",
                    "icon": "mdi:thermometer",
                ],
            ]),
        ]))

        let entity = try #require(states.entities.first)
        #expect(entity.entityId == "sensor.kitchen")
        #expect(entity.domain == "sensor")
        #expect(entity.friendlyName == "Kitchen")
        #expect(entity.icon == "mdi:thermometer")
        #expect(entity.deviceClass == "temperature")
        #expect(states.calendars.isEmpty)
    }

    @Test func keepsFullCalendarStatesAndValidatesZoneAttributes() throws {
        let calendar = state("calendar.work", attributes: ["supported_features": 3])
        let zone = state("zone.home", attributes: [
            "latitude": 1.0,
            "longitude": 2.0,
            "radius": 100.0,
            "passive": false,
        ])
        let states = try AppDatabaseStates(data: .array([
            state("zone.invalid"), zone, calendar, state("light.kitchen"),
        ]))

        #expect(states.entities.map(\.entityId) == ["zone.home", "calendar.work", "light.kitchen"])
        #expect(states.calendars.count == 1)
        let work = try #require(states.calendars.first)
        #expect(work.entityId == "calendar.work")
        #expect(work.state == "on")
        #expect(work.attributes["supported_features"] as? Int == 3)
        #expect(work.lastUpdated > work.lastChanged)
    }

    @Test func skipsBadRowsAndKeepsTheFirstValidRowPerID() throws {
        let states = try AppDatabaseStates(data: .array([
            .empty,
            state("no_domain_separator"),
            state(".missing"),
            state("sensor."),
            .dictionary(["entity_id": "sensor.bad", "state": "on"]),
            .dictionary(["entity_id": "sensor.incomplete", "attributes": [String: Any]()]),
            .dictionary(["entity_id": "calendar.work", "state": "on", "attributes": [String: Any]()]),
            state("calendar.work", attributes: ["friendly_name": "Work"]),
            state("calendar.work", attributes: ["friendly_name": "Duplicate"]),
            state("custom_domain.device"),
        ]))

        #expect(states.entities.map(\.entityId) == ["calendar.work", "custom_domain.device"])
        #expect(states.entities.first?.friendlyName == "Work")
        #expect(states.calendars.count == 1)
        #expect(states.calendars.first?.attributes["friendly_name"] as? String == "Work")
    }

    @Test func rejectsInvalidResponsesAndAcceptsAnEmptyList() throws {
        #expect(throws: HADataError.couldntTransform(key: "root")) {
            try AppDatabaseStates(data: .dictionary([:]))
        }
        let states = try AppDatabaseStates(data: .array([]))
        #expect(states.entities.isEmpty)
        #expect(states.calendars.isEmpty)
    }
}
