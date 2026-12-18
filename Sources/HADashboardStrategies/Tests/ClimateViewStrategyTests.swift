import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The climate panel: each area led by its temperature and humidity, then its climate devices.
struct ClimateViewStrategyTests {
    private func view(
        _ config: HADashboardValue = [:],
        hass: HomeAssistantSnapshot = FixtureHome.snapshot
    ) -> HADashboardValue {
        ClimateViewStrategy.generate(config: config, hass: hass, strings: HomeDashboardStrings())
    }

    @Test func anAreasSensorsLeadItsClimateDevices() {
        let sections = view().list("sections")
        #expect(sections.map(\.headings) == [["Ground floor", "Living room", "Kitchen"], ["Upstairs", "Bedroom"]])
        #expect(sections.map(\.cardEntities) == [
            [
                "sensor.living_room_temperature", "sensor.living_room_humidity", "climate.thermostat",
                "binary_sensor.kitchen_window",
            ],
            ["cover.bedroom_blind"],
        ])
    }

    @Test func anAreasSensorIsNamedForWhatItMeasuresAndShowsItsTrend() {
        let cards = view().list("sections").first?.list("cards") ?? []
        let temperature = cards.first { $0["entity"]?.stringValue == "sensor.living_room_temperature" }
        let humidity = cards.first { $0["entity"]?.stringValue == "sensor.living_room_humidity" }
        #expect(temperature?["name"]?.stringValue == "Temperature")
        #expect(humidity?["name"]?.stringValue == "Humidity")
        #expect(temperature?["features"] == [["type": "trend-graph"]])
        let thermostat = cards.first { $0["entity"]?.stringValue == "climate.thermostat" }
        #expect(thermostat?["features"] == [["type": "target-temperature"]])
    }

    @Test func aHiddenSensorIsLeftOut() {
        let sections = view(["hidden": ["sensor.living_room_humidity", "binary_sensor.kitchen_window"]])
            .list("sections")
        #expect(sections.first?.cardEntities == ["sensor.living_room_temperature", "climate.thermostat"])
        #expect(sections.first?.headings == ["Ground floor", "Living room"])
    }

    @Test func climateDevicesInNoAreaComeLast() {
        var hass = FixtureHome.snapshot
        hass.states["fan.attic"] = DashboardEntityState(entityId: "fan.attic", state: "off")
        let sections = view(hass: hass).list("sections")
        #expect(sections.last?.headings == ["Other devices"])
        #expect(sections.last?.cardEntities == ["fan.attic"])
        hass.areas = []
        #expect(view(hass: hass).list("sections").first?.headings == ["Devices"])
    }
}
