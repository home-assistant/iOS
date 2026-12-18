import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The maintenance panel: every battery and problem sensor, area by area.
struct MaintenanceViewStrategyTests {
    private let view = MaintenanceViewStrategy.generate(hass: FixtureHome.snapshot, strings: HomeDashboardStrings())

    @Test func batteriesAndProblemsAreGroupedByFloorThenArea() {
        let sections = view.list("sections")
        #expect(sections.map(\.headings) == [["Ground floor", "Living room", "Kitchen"], ["Other devices"]])
        #expect(sections.map(\.cardEntities) == [
            ["sensor.remote_battery", "sensor.coffee_machine_battery", "binary_sensor.dishwasher_problem"],
            ["sensor.phone_battery"],
        ])
    }

    @Test func aBatteryIsNamedAfterItsDeviceAndAProblemAfterBoth() {
        let cards = view.list("sections").flatMap { $0.list("cards") }
        func name(_ entityId: String) -> HADashboardValue? {
            cards.first { $0["entity"]?.stringValue == entityId }?["name"]
        }
        #expect(name("sensor.coffee_machine_battery") == ["type": "device"])
        #expect(name("binary_sensor.dishwasher_problem") == [["type": "device"], ["type": "entity"]])
    }

    @Test func anEntityWithoutADeviceKeepsItsOwnName() {
        var hass = FixtureHome.snapshot
        hass.states["sensor.smoke_alarm_battery"] = DashboardEntityState(
            entityId: "sensor.smoke_alarm_battery",
            state: "90",
            attributes: ["device_class": "battery"]
        )
        let cards = MaintenanceViewStrategy.generate(hass: hass, strings: HomeDashboardStrings())
            .list("sections").flatMap { $0.list("cards") }
        let tile = cards.first { $0["entity"]?.stringValue == "sensor.smoke_alarm_battery" }
        #expect(tile?["name"] == ["type": "entity"])
    }
}
