import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The lights panel: every light, area by area.
struct LightViewStrategyTests {
    private func view(
        _ config: HADashboardValue = [:],
        hass: HomeAssistantSnapshot = FixtureHome.snapshot
    ) -> HADashboardValue {
        LightViewStrategy.generate(config: config, hass: hass, strings: HomeDashboardStrings())
    }

    @Test func lightsAreGroupedByFloorThenAreaWithTheRestUnderOtherLights() {
        let sections = view().list("sections")
        #expect(sections.map(\.headings) == [
            ["Ground floor", "Living room", "Kitchen"], ["Upstairs", "Bedroom"], ["Other lights"],
        ])
        #expect(sections.map(\.cardEntities) == [
            ["light.living_room_ceiling", "light.living_room_lamp", "light.kitchen"],
            ["light.bedroom_lamp"],
            ["light.porch", "light.downstairs"],
        ])
        #expect(view()["max_columns"]?.intValue == 2)
    }

    @Test func eachAreaHasASwitchForAllItsLightsOnAWideScreen() throws {
        let cards = try #require(view().list("sections").first).list("cards")
        let toggle = cards.first { $0["type"]?.stringValue == "toggle-group" }
        #expect(toggle?["entities"] == ["light.living_room_ceiling", "light.living_room_lamp"])
        #expect(toggle?["visibility"] == [["condition": "view_columns", "min": 2]])
    }

    @Test func onAPhoneTheAreaHeadingTurnsTheLightsOnOrOff() throws {
        let heading = try #require(view().list("sections").first).list("cards")[1]
        #expect(heading["heading"]?.stringValue == "Living room")
        let badges = heading.list("badges")
        #expect(badges.map { $0["tap_action"]?["perform_action"]?.stringValue } == ["light.turn_on", "light.turn_off"])
        #expect(badges.allSatisfy { $0["visibility"]?.arrayValue?.first == ["condition": "view_columns", "max": 1] })
        #expect(heading["tap_action"] == ["action": "navigate", "navigation_path": "/home/areas-living_room"])
    }

    @Test func withoutTheHomePanelAnAreaHeadingLeadsNowhere() throws {
        var hass = FixtureHome.snapshot
        hass.panels.remove("home")
        let heading = try #require(view(hass: hass).list("sections").first).list("cards")[1]
        #expect(heading["tap_action"] == nil)
    }

    @Test func aBlankBeforeEveryThirdTileKeepsTheSwitchesColumnFree() {
        var hass = FixtureHome.snapshot
        for index in 1 ... 4 {
            let entityId = "light.garage_\(index)"
            hass.states[entityId] = DashboardEntityState(entityId: entityId, state: "off")
            hass.entities[entityId] = FixtureHome.entry(entityId, area: "garage", platform: "hue")
        }
        let garage = view(hass: hass).list("sections").first { $0.headings.contains("Garage") }
        #expect(garage?.cardTypes == [
            "heading", "heading", "toggle-group", "tile", "tile", "tile", "vertical-stack", "tile",
        ])
    }

    @Test func theLightsPanelShowsNoControlsOnItsTiles() {
        let tiles = view().list("sections").flatMap { $0.list("cards") }.filter { $0["type"]?.stringValue == "tile" }
        #expect(!tiles.isEmpty)
        #expect(tiles.allSatisfy { $0["features"] == nil })
    }

    @Test func hiddenLightsAreLeftOut() {
        let sections = view(["hidden": ["light.porch", "light.downstairs", "light.bedroom_lamp"]]).list("sections")
        #expect(sections.map(\.headings) == [["Ground floor", "Living room", "Kitchen"]])
    }

    @Test func withOnlyLightsInNoAreaTheyAreTheLights() {
        var hass = FixtureHome.snapshot
        hass.areas = []
        #expect(view(hass: hass).list("sections").map(\.headings) == [["Lights"]])
    }
}
