import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The security panel: favorites, then the security devices area by area, beside the active alerts
/// and the day's activity.
struct SecurityViewStrategyTests {
    private func view(
        _ config: HADashboardValue = [:],
        hass: HomeAssistantSnapshot = FixtureHome.snapshot
    ) -> HADashboardValue {
        SecurityViewStrategy.generate(config: config, hass: hass, strings: HomeDashboardStrings())
    }

    @Test func securityDevicesAreGroupedByFloorThenArea() {
        let sections = view().list("sections")
        #expect(sections.map(\.headings) == [["Ground floor", "Kitchen"], ["Other areas", "Garage"], ["Other devices"]])
        #expect(sections.map(\.cardEntities) == [
            ["binary_sensor.kitchen_window"],
            ["camera.driveway", "lock.garage", "cover.garage_door"],
            ["alarm_control_panel.home", "binary_sensor.hallway_smoke"],
        ])
        #expect(view()["max_columns"]?.intValue == 3)
    }

    @Test func favoritesComeFirstWhenTheyAreSecurityDevices() {
        let sections = view(["favorite_entities": ["lock.garage", "light.kitchen", "camera.gone"]]).list("sections")
        #expect(sections.first?.headings == ["Favorites"])
        #expect(sections.first?.cardEntities == ["lock.garage"])
    }

    @Test func theSidebarHoldsTheDaysActivity() throws {
        let sidebar = try #require(view()["sidebar"])
        let logbook = sidebar.list("sections").first?.list("cards").last
        #expect(logbook?["type"]?.stringValue == "logbook")
        let target = logbook?["target"]?["entity_id"]?.stringArrayValue ?? []
        #expect(target.last == "person.bruno")
        #expect(target.contains("lock.garage"))
        #expect(sidebar["visibility"] == nil)
        #expect(sidebar["content_label"]?.stringValue == "Devices")
    }

    @Test func withoutTheLogbookThereIsNoActivity() {
        var hass = FixtureHome.snapshot
        hass.components = []
        #expect(view(hass: hass)["sidebar"] == nil)
    }

    @Test func activeAlertsShowInTheSidebarInTheirSeveritysColor() throws {
        var hass = FixtureHome.snapshot
        hass.components = []
        let config: HADashboardValue = [
            "alert_entities": [["entity": "binary_sensor.hallway_smoke"], ["entity": "lock.garage"]],
        ]
        let sidebar = try #require(view(config, hass: hass)["sidebar"])
        let cards = sidebar.list("sections").first?.list("cards") ?? []
        #expect(cards.first?["heading"]?.stringValue == "Active alerts")
        #expect(cards.dropFirst().map { $0["alert_color"]?.stringValue } == ["red", "amber"])
        #expect(cards.dropFirst().map { $0["visibility"]?.arrayValue?.first?["state"] } == [
            "on", ["jammed", "unlocked", "open"],
        ])
        // With nothing but alerts in it, the sidebar only shows while one is active.
        #expect(sidebar["visibility"]?.arrayValue?.first?["condition"]?.stringValue == "or")
    }
}
