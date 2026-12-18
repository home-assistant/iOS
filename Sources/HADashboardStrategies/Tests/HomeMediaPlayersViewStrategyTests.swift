import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The view of every media player, grouped by floor and area.
struct HomeMediaPlayersViewStrategyTests {
    private func view(_ hass: HomeAssistantSnapshot = FixtureHome.snapshot) -> HADashboardValue {
        HomeMediaPlayersViewStrategy.generate(hass: hass, strings: HomeDashboardStrings())
    }

    @Test func playersAreGroupedByFloorThenArea() {
        let sections = view().list("sections")
        #expect(sections.map(\.headings) == [["Ground floor", "Living room", "Kitchen"]])
        #expect(sections[0].cardEntities == ["media_player.living_room_tv", "media_player.kitchen_speaker"])
        #expect(sections[0].cardTypes == ["heading", "heading", "media-control", "heading", "media-control"])
    }

    @Test func anAreasSubtitleOpensItsView() {
        let subtitle = view().list("sections").first?.list("cards")[1]
        #expect(subtitle?["heading_style"]?.stringValue == "subtitle")
        #expect(subtitle?["tap_action"] == ["action": "navigate", "navigation_path": "areas-living_room"])
    }

    @Test func playersInNoAreaComeLast() {
        var hass = FixtureHome.snapshot
        hass.states["media_player.radio"] = DashboardEntityState(entityId: "media_player.radio", state: "off")
        let sections = view(hass).list("sections")
        #expect(sections.map(\.headings) == [["Ground floor", "Living room", "Kitchen"], ["Other media players"]])
        #expect(sections[1].cardEntities == ["media_player.radio"])
    }

    @Test func withOnlyPlayersInNoAreaTheyAreTheMediaPlayers() {
        var hass = FixtureHome.snapshot
        hass.areas = []
        let sections = view(hass).list("sections")
        #expect(sections.map(\.headings) == [["Media players"]])
    }

    @Test func playersOnOneFloorOnlyGoUnderAreas() {
        var hass = FixtureHome.snapshot
        hass.floors = [FixtureHome.floors[0]]
        hass.areas = FixtureHome.areas.filter { $0.floorId == "ground" }
        #expect(view(hass).list("sections").first?.headings.first == "Areas")
    }

    @Test func playersInAreasOnNoFloorGoUnderOtherAreas() {
        var hass = FixtureHome.snapshot
        hass.entities["media_player.kitchen_speaker"] = FixtureHome.entry(
            "media_player.kitchen_speaker",
            area: "garage",
            platform: "sonos"
        )
        let sections = view(hass).list("sections")
        #expect(sections.map(\.headings) == [["Ground floor", "Living room"], ["Other areas", "Garage"]])
        #expect(view(hass)["max_columns"]?.intValue == 2)
    }
}
