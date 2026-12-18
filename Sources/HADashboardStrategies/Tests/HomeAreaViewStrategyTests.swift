import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The view of one area: its lights, climate, security and media players, scenes, the rest of its
/// devices one by one, and its automations.
struct HomeAreaViewStrategyTests {
    private func area(
        _ areaId: String,
        _ options: [String: HADashboardValue] = [:],
        hass: HomeAssistantSnapshot = FixtureHome.snapshot
    ) -> HADashboardValue? {
        let config = HADashboardValue.object(["type": "home-area", "area": .string(areaId), "home_panel": true])
            .merging(options)
        return HomeAreaViewStrategy.generate(config: config, hass: hass, strings: HomeDashboardStrings())
    }

    @Test func anAreaThatDoesNotExistHasNoView() {
        #expect(area("cellar") == nil)
        #expect(HomeAreaViewStrategy.generate(config: [:], hass: FixtureHome.snapshot, strings: .init()) == nil)
    }

    @Test func theLivingRoomsSectionsComeInTheFrontendsOrder() throws {
        let view = try #require(area("living_room"))
        #expect(view.list("sections").map(\.headings) == [
            ["Lights"], ["Climate"], ["Media players"], ["Scenes"], [""], ["Climate sensor"], ["Remote"],
            ["Automations"],
        ])
        #expect(view["max_columns"]?.intValue == 3)
        #expect(view["header"] == ["badges_position": "bottom"])
    }

    @Test func eachSectionHoldsItsEntities() throws {
        let sections = try #require(area("living_room")).list("sections")
        #expect(sections.map(\.cardEntities) == [
            ["light.living_room_ceiling", "light.living_room_lamp"],
            ["climate.thermostat"],
            ["media_player.living_room_tv"],
            ["scene.movie_night"],
            [],
            ["sensor.living_room_temperature", "sensor.living_room_humidity"],
            ["binary_sensor.remote_charging"],
            ["automation.lights_at_sunset"],
        ])
    }

    @Test func theAreasTemperatureAndHumidityAreItsBadges() throws {
        let view = try #require(area("living_room"))
        #expect(view["badges"] == [
            ["entity": "sensor.living_room_temperature", "type": "entity", "color": "red"],
            ["entity": "sensor.living_room_humidity", "type": "entity", "color": "indigo"],
        ])
        #expect(area("kitchen")?["badges"] == [])
    }

    @Test func theLightsHeadingTurnsEveryLightOfTheAreaOnOrOff() throws {
        let lights = try #require(area("living_room")?.list("sections").first)
        let heading = lights.list("cards")[0]
        #expect(heading["tap_action"] == ["action": "navigate", "navigation_path": "/light?historyBack=1"])
        let badges = heading.list("badges")
        #expect(badges.map { $0["tap_action"]?["perform_action"]?.stringValue } == ["light.turn_on", "light.turn_off"])
        #expect(badges.map { $0["label"]?.stringValue } == [
            "Off, turn on all lights in Living room",
            "On, turn off all lights in Living room",
        ])
        let target: HADashboardValue = ["entity_id": ["light.living_room_ceiling", "light.living_room_lamp"]]
        #expect(badges.allSatisfy { $0["tap_action"]?["target"] == target })
        // "On" shows while any light is on, "Off" while none is.
        #expect(badges[0]["visibility"]?.arrayValue?.first?["condition"]?.stringValue == "not")
        #expect(badges[1]["visibility"]?.arrayValue?.first?["condition"]?.stringValue == "or")
    }

    @Test func aTileGetsTheOneControlItsEntitySupports() throws {
        let sections = try #require(area("living_room")).list("sections")
        let lights = sections[0].list("cards").dropFirst()
        #expect(lights.map { $0["features"] } == [[["type": "light-brightness"]], nil])
        #expect(sections[1].list("cards")[1]["features"] == [["type": "target-temperature"]])
    }

    @Test func aDeviceSectionIsHeadedByTheDeviceWithItsBatteryAsABadge() throws {
        let sections = try #require(area("kitchen")).list("sections")
        let coffee = try #require(sections.first { $0.headings == ["Coffee machine"] })
        let heading = coffee.list("cards")[0]
        #expect(heading.list("badges") == [
            ["entity": "sensor.coffee_machine_battery", "type": "entity", "tap_action": ["action": "more-info"]],
        ])
        #expect(heading["tap_action"] == [
            "action": "navigate",
            "navigation_path": "/config/devices/device/dev_coffee",
        ])
        // The firmware is configuration, so it is not a tile.
        #expect(coffee.cardEntities == ["switch.coffee_machine"])
        // Under its device's name a tile names only its entity.
        #expect(coffee.list("cards")[1]["name"] == ["type": "entity"])
    }

    @Test func anEntityInTwoSummariesShowsInBoth() throws {
        let sections = try #require(area("kitchen")).list("sections")
        #expect(sections.map(\.headings) == [
            ["Lights"], ["Climate"], ["Security"], ["Media players"], [""], ["Coffee machine"], ["Dishwasher"],
        ])
        #expect(sections[1].cardEntities == ["binary_sensor.kitchen_window"])
        #expect(sections[2].cardEntities == ["binary_sensor.kitchen_window"])
    }

    @Test func aHiddenEntityIsLeftOut() throws {
        let sections = try #require(area("bedroom")).list("sections")
        #expect(sections.flatMap(\.cardEntities) == ["light.bedroom_lamp", "cover.bedroom_blind"])
    }

    @Test func theUsersHiddenEntitiesAreLeftOutOfTheirSummary() throws {
        let view = try #require(area("living_room", ["light_hidden_entities": ["light.living_room_lamp"]]))
        #expect(view.list("sections").first?.cardEntities == ["light.living_room_ceiling"])
    }

    @Test func aSingleSectionTakesTheFullWidth() throws {
        let view = try #require(area("garage"))
        let sections = view.list("sections")
        #expect(sections.map(\.headings) == [["Security"]])
        #expect(sections[0]["column_span"]?.intValue == 2)
        #expect(view["max_columns"]?.intValue == 2)
        // A camera gets its picture rather than a tile.
        #expect(sections[0].cardTypes == ["heading", "picture-entity", "tile", "tile"])
        #expect(sections[0].cardEntities == ["camera.driveway", "lock.garage", "cover.garage_door"])
    }

    @Test func aSummaryHeadingOpensItsPanelOnlyWhenThereIsOne() throws {
        var hass = FixtureHome.snapshot
        hass.panels = []
        let sections = try #require(area("living_room", hass: hass)).list("sections")
        #expect(sections[0].list("cards")[0]["tap_action"] == nil)
        #expect(sections[1].list("cards")[0]["tap_action"] == nil)
        // The media players have a view of the home dashboard rather than a panel.
        #expect(sections[2].list("cards")[0]["tap_action"] == [
            "action": "navigate",
            "navigation_path": "media-players?historyBack=1",
        ])
    }

    @Test func onlyAnAdministratorIsLedIntoTheSettings() throws {
        var hass = FixtureHome.snapshot
        hass.user = DashboardUser(id: "guest")
        let sections = try #require(area("living_room", hass: hass)).list("sections")
        let headings = sections.map { $0.list("cards").first }
        #expect(headings[3]?["tap_action"] == nil)
        #expect(headings[5]?["tap_action"] == nil)
        #expect(headings[7]?["tap_action"] == nil)
    }

    @Test func entitiesWithoutADeviceGoUnderOthers() throws {
        var hass = FixtureHome.snapshot
        hass.entities["sensor.printer_ink"] = FixtureHome.entry("sensor.printer_ink", area: "garage", platform: "ipp")
        let sections = try #require(area("garage", hass: hass)).list("sections")
        #expect(sections.last?.headings == ["Others"])
        #expect(sections.last?.cardEntities == ["sensor.printer_ink"])
    }

    @Test func anEmptyAreaInvitesTheAdministratorToAddDevices() throws {
        let view = try #require(area("attic"))
        #expect(view["type"]?.stringValue == "panel")
        let card = try #require(view.list("cards").first)
        #expect(card["type"]?.stringValue == "empty-state")
        #expect(card["icon"]?.stringValue == "mdi:home-roof")
        #expect(card.list("buttons").compactMap { $0["text"]?.stringValue } == [
            "Add new device", "Assign existing device",
        ])
        #expect(area("attic", ["home_panel": false])?.list("cards").first?["buttons"] == nil)
    }

    @Test func anEmptyAreaWithoutAnIconHasTheDefaultOne() {
        var hass = FixtureHome.snapshot
        hass.areas.append(DashboardArea(areaId: "shed", name: "Shed"))
        #expect(area("shed", hass: hass)?.list("cards").first?["icon"]?.stringValue == "mdi:shape-square-rounded-plus")
    }

    @Test func anAreasViewIsCalledByItsId() {
        #expect(HomeAreaViewStrategy.path(forArea: "living_room") == "areas-living_room")
    }
}
