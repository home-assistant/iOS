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

    @Test func zonesAndEntitiesThatSayWhereTheyAreAreShownButNotPassiveZones() throws {
        let entities = try [
            entity(
                "zone.home",
                "0",
                [
                    "latitude": 52.37,
                    "longitude": 4.89,
                    "radius": 100.0,
                    "passive": false,
                    "friendly_name": "Home",
                    "icon": "mdi:home",
                ]
            ),
            entity("zone.shop", "0", ["latitude": 52.4, "longitude": 4.9, "radius": 50.0, "passive": true]),
            entity("device_tracker.car", "not_home", [
                "latitude": 52.1, "longitude": 4.3, "gps_accuracy": 20, "friendly_name": "Family car",
            ]),
            entity("sensor.temperature", "21", [:]),
        ]
        let places = MapRules.places(entities: entities, presenter: presenter)
        #expect(places.map(\.entityId) == ["zone.home", "device_tracker.car"])
        let home = try #require(places.first)
        #expect(home.kind == .zone)
        #expect(home.radius == 100)
        #expect(home.color == .primary)
        #expect(home.icon == "mdi:home")
        let car = places[1]
        #expect(car.kind == .entity)
        #expect(car.label == "Fc")
        #expect(car.radius == 20)
        #expect(car.color == .palette(MapRules.paletteIndex(of: "device_tracker.car")))
        // An ordinary map card draws passive zones, in the secondary colour.
        let shop = try #require(
            MapRules.places(entities: entities, presenter: presenter, includesPassiveZones: true)
                .first { $0.entityId == "zone.shop" }
        )
        #expect(shop.isPassive)
        #expect(shop.color == .secondaryText)
    }

    @Test func whoIsAtHomeIsDrawnTooButNotWhatIsHidden() throws {
        let entities = try [
            entity("person.anne", "home", ["latitude": 52.37, "longitude": 4.89, "friendly_name": "Anne"]),
            entity("device_tracker.hidden", "home", ["latitude": 52.37, "longitude": 4.89]),
        ]
        #expect(
            MapRules.places(entities: entities, presenter: presenter, hiddenEntityIds: ["device_tracker.hidden"])
                .map(\.entityId) == ["person.anne"]
        )
    }

    @Test func aPersonStandsInForTheTrackerItFollows() throws {
        let entities = try [
            entity("person.anne", "not_home", [
                "latitude": 51.9, "longitude": 4.4, "source": "device_tracker.phone", "friendly_name": "Anne de Smith",
            ]),
            entity("device_tracker.phone", "not_home", ["latitude": 51.9, "longitude": 4.4]),
        ]
        let places = MapRules.places(entities: entities, presenter: presenter)
        #expect(places.map(\.entityId) == ["person.anne"])
        #expect(places.first?.label == "AdS")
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

    @Test func markersSayInitialsAndTakeAColourOfThePaletteByTheirId() {
        #expect(MapRules.initials(of: "anne", count: 3) == "a")
        #expect(MapRules.initials(of: "Anne de Vries Smith", count: 3) == "AdV")
        #expect(MapRules.initials(of: "Work Place North", count: 2) == "WP")
        #expect(MapRules.initials(of: "", count: 3) == "?")
        // The frontend's `hashIndex`, checked against it.
        #expect(MapRules.paletteIndex(of: "device_tracker.car") == 48)
        #expect(MapRules.paletteIndex(of: "person.anne") == 50)
        #expect(MapRules.paletteIndex(of: "zone.work") == 50)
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
            radius: 12,
            color: .palette(MapRules.paletteIndex(of: "person.anne"))
        ))
        let zone = try entity("zone.home", "1", ["latitude": 52.0, "longitude": 5.0, "radius": 100.0, "passive": false])
        let inZone = try entity("person.bob", "home", ["in_zones": ["zone.home"]])
        #expect(MapRules.place(of: inZone, presenter: presenter) == nil)
        #expect(MapRules.place(of: inZone, presenter: presenter, states: ["zone.home": zone])?.latitude == 52.0)
    }

    @Test func theOverviewListsPeopleDevicesAndZonesInTheFrontendsOrder() throws {
        let entities = try [
            entity("person.zed", "not_home", ["latitude": 1.0, "longitude": 1.0, "friendly_name": "Zed"]),
            entity("person.amy", "unknown", ["friendly_name": "Amy"]),
            entity("person.me", "home", ["user_id": "u1", "friendly_name": "Bruno", "latitude": 2.0, "longitude": 2.0]),
            entity("device_tracker.phone", "home", ["latitude": 1.0, "longitude": 1.0, "friendly_name": "Phone"]),
            entity("device_tracker.lost", "not_home", ["friendly_name": "Lost"]),
            entity(
                "zone.work",
                "2",
                ["latitude": 52.0, "longitude": 5.0, "radius": 100.0, "passive": false, "friendly_name": "Work"]
            ),
            entity(
                "zone.home",
                "1",
                ["latitude": 52.3, "longitude": 4.9, "radius": 100.0, "passive": false, "friendly_name": "Home"]
            ),
            entity(
                "zone.mall",
                "0",
                ["latitude": 51.0, "longitude": 4.0, "radius": 100.0, "passive": true, "friendly_name": "Mall"]
            ),
        ]
        let people = MapOverview.rows(.people, entities: entities, presenter: presenter, userId: "u1")
        #expect(people.map(\.entityId) == ["person.me", "person.zed", "person.amy"])
        #expect(people.first?.isMe == true)
        #expect(people.last?.isLocated == false)
        #expect(
            MapOverview.rows(.devices, entities: entities, presenter: presenter, userId: nil).map(\.entityId)
                == ["device_tracker.phone"]
        )
        let zones = MapOverview.rows(.zones, entities: entities, presenter: presenter, userId: nil)
        #expect(zones.map(\.entityId) == ["zone.home", "zone.work"])
        #expect(zones.last?.peopleCount == 2)
        #expect(MapOverview.tabs(entities: entities, presenter: presenter) == [.people, .devices, .zones])
    }
}
