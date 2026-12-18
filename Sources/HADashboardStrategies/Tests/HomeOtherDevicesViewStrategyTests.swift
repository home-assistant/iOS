import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The view of the devices that are in no area.
struct HomeOtherDevicesViewStrategyTests {
    private func view(
        _ config: HADashboardValue = ["home_panel": true],
        hass: HomeAssistantSnapshot = FixtureHome.snapshot
    ) -> HADashboardValue {
        HomeOtherDevicesViewStrategy.generate(config: config, hass: hass, strings: HomeDashboardStrings())
    }

    @Test func onlyDevicesInNoAreaAreListedWithTheirPrimaryEntities() {
        let sections = view().list("sections")
        // The phone is left out (mobile_app), the remote is in its parent's area, and entities
        // without a device are not devices.
        #expect(sections.map(\.headings) == [["Printer"]])
        let list = sections[0].list("cards")[1]
        #expect(list == [
            "type": "entities",
            "entities": [["entity": "sensor.printer_ink", "name": ["type": "entity"]]],
        ])
        #expect(sections[0]["column_span"]?.intValue == 2)
    }

    @Test func anAdministratorOnTheHomePanelCanAssignTheDeviceAnArea() {
        let heading = view().list("sections").first?.list("cards").first
        #expect(heading?.list("badges") == [
            [
                "type": "button",
                "icon": "mdi:home-plus",
                "text": "Assign area",
                "tap_action": [
                    "action": "fire-dom-event",
                    "home_panel": ["type": "assign_area", "device_id": "dev_printer"],
                ],
            ],
        ])
        #expect(heading?["tap_action"] == [
            "action": "navigate",
            "navigation_path": "/config/devices/device/dev_printer",
        ])
        #expect(view([:]).list("sections").first?.list("cards").first?.list("badges") == [])
    }

    @Test func otherUsersCannotOpenTheDevice() {
        var hass = FixtureHome.snapshot
        hass.user = DashboardUser(id: "guest")
        let heading = view(hass: hass).list("sections").first?.list("cards").first
        #expect(heading?["tap_action"] == ["action": "none"])
        #expect(heading?.list("badges") == [])
    }

    @Test func devicesAreListedInTheOrderTheirEntitiesAreMet() {
        var hass = FixtureHome.snapshot
        hass.devices["dev_nas"] = DashboardDevice(id: "dev_nas")
        hass.states["sensor.nas_disk"] = DashboardEntityState(entityId: "sensor.nas_disk", state: "12")
        hass.entities["sensor.nas_disk"] = FixtureHome.entry("sensor.nas_disk", device: "dev_nas", platform: "synology")
        hass.entityOrder.insert("sensor.nas_disk", at: 0)
        let view = view(hass: hass)
        // A device without a name is called so.
        #expect(view.list("sections").map(\.headings) == [["Unnamed device"], ["Printer"]])
        #expect(view["max_columns"]?.intValue == 2)
        #expect(view.list("sections").allSatisfy { $0["column_span"] == nil })
    }

    @Test func whenEveryDeviceIsInAnAreaTheViewSaysSo() {
        var hass = FixtureHome.snapshot
        hass.devices["dev_printer"] = DashboardDevice(id: "dev_printer", name: "Printer", areaId: "garage")
        let view = view(hass: hass)
        #expect(view["type"]?.stringValue == "panel")
        #expect(view.list("cards").first?["title"]?.stringValue == "All devices are organized")
    }
}
