import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What the map of the home shows, and where.
@MainActor
struct MapRulesTests {
    private let presenter = DashboardEntityPresenter(
        hass: HomeAssistantSnapshot(),
        strings: DashboardStrings(),
        describer: DashboardEntityDescriber()
    )

    private func entity(_ entityId: String, _ state: String, _ attributes: [String: Any]) throws -> HAEntity {
        try #require(Fixtures.entity(entityId, state, attributes))
    }

    @Test func zonesAndEntitiesThatSayWhereTheyAreAreShown() throws {
        let entities = try [
            entity(
                "zone.home",
                "0",
                ["latitude": 52.37, "longitude": 4.89, "radius": 100.0, "passive": false, "friendly_name": "Home"]
            ),
            entity("zone.shop", "0", ["latitude": 52.4, "longitude": 4.9, "radius": 50.0, "passive": true]),
            entity("device_tracker.car", "not_home", [
                "latitude": 52.1, "longitude": 4.3, "gps_accuracy": 20, "friendly_name": "Family car",
            ]),
            entity("sensor.temperature", "21", [:]),
        ]
        let places = MapRules.places(entities: entities, presenter: presenter)
        #expect(places.map(\.entityId) == ["zone.home", "zone.shop", "device_tracker.car"])
        let home = try #require(places.first)
        #expect(home.kind == .zone)
        #expect(home.radius == 100)
        #expect(places[1].isPassive)
        let car = places[2]
        #expect(car.kind == .entity)
        #expect(car.label == "FC")
        #expect(car.radius == 20)
    }

    @Test func whoIsAtHomeIsNotDrawnAgain() throws {
        let entities = try [
            entity("person.anne", "home", ["latitude": 52.37, "longitude": 4.89, "friendly_name": "Anne"]),
        ]
        #expect(MapRules.places(entities: entities, presenter: presenter).isEmpty)
    }

    @Test func aPersonStandsInForTheTrackerItFollows() throws {
        let entities = try [
            entity("person.anne", "not_home", [
                "latitude": 51.9, "longitude": 4.4, "source": "device_tracker.phone", "friendly_name": "Anne Smith",
            ]),
            entity("device_tracker.phone", "not_home", ["latitude": 51.9, "longitude": 4.4]),
        ]
        let places = MapRules.places(entities: entities, presenter: presenter)
        #expect(places.map(\.entityId) == ["person.anne"])
        #expect(places.first?.label == "AS")
    }

    @Test func aPersonInAZoneIsWhereTheZoneIs() throws {
        let entities = try [
            entity("zone.work", "1", ["latitude": 52.0, "longitude": 5.0, "radius": 80.0, "passive": false]),
            entity("zone.mall", "1", ["latitude": 51.0, "longitude": 4.0, "radius": 30.0, "passive": true]),
            entity("person.bob", "Work", ["in_zones": ["zone.mall", "zone.work"], "friendly_name": "Bob"]),
        ]
        let bob = try #require(
            MapRules.places(entities: entities, presenter: presenter)
                .first { $0.entityId == "person.bob" }
        )
        // A passive zone does not take people in it.
        #expect(bob.latitude == 52.0)
        #expect(bob.longitude == 5.0)
    }

    @Test func aMarkerSaysTheFirstLettersOfTheName() {
        #expect(MapRules.label(for: "anne") == "A")
        #expect(MapRules.label(for: "Anne de Vries") == "AD")
        #expect(MapRules.label(for: "") == "?")
    }

    @Test func anEntitysOwnDetailsPutItOnTheMapWhereverItSaysItIs() throws {
        let atHome = try entity("person.anne", "home", [
            "latitude": 52.37, "longitude": 4.89, "gps_accuracy": 12, "friendly_name": "Anne Therese",
        ])
        #expect(MapRules.place(of: atHome, presenter: presenter) == MapPlace(
            entityId: "person.anne",
            kind: .entity,
            name: "Anne Therese",
            label: "AT",
            latitude: 52.37,
            longitude: 4.89,
            radius: 12
        ))
        let nowhere = try entity("person.bob", "not_home", ["in_zones": ["zone.home"]])
        #expect(MapRules.place(of: nowhere, presenter: presenter) == nil)
    }
}
