#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import Testing

/// The hook the settings' pages ask for what the integrations' panels add to them: what it hands
/// back for which integration, to whom.
@MainActor
struct DashboardIntegrationElementsTests {
    private var elements: DashboardIntegrationElements {
        .integrations(host: DashboardIntegrationsPreviewFixtures.host())
    }

    @Test func nothingIsAddedUnlessAHostSaysSo() {
        let none = DashboardIntegrationElements()
        #expect(none.integrationPage("zha", []) == nil)
        #expect(none.entryPanelAddress(ConfigEntry(entryId: "zha", domain: "zha", title: "Zigbee")) == nil)
        #expect(none.devicePage(ConfigDevice(id: "d"), ["zha"]) == nil)
    }

    @Test func anIntegrationsPageGetsASectionWhenItHasAPanelOrIsAProtocol() {
        for domain in ["zha", "zwave_js", "matter", "mqtt", "thread", "bluetooth", "modbus"] {
            #expect(elements.integrationPage(domain, []) != nil, "\(domain)")
        }
        #expect(elements.integrationPage("hue", []) == nil)
        // Not loaded on the fixture server, and no protocol: no panel to go to.
        #expect(elements.integrationPage("dhcp", []) == nil)
        #expect(IntegrationPageSection<DashboardPanelsPreviewHost>.hasContent(domain: "dhcp", components: ["dhcp"]))
        // A protocol offers "Add device" whether or not it is loaded.
        #expect(IntegrationPageSection<DashboardPanelsPreviewHost>.hasContent(domain: "zha", components: []))
    }

    @Test func anEntryIsConfiguredInItsIntegrationsPanel() {
        let entry = ConfigEntry(entryId: "01ZW", domain: "zwave_js", title: "Z-Wave", supportsOptions: true)
        #expect(elements.entryPanelAddress(entry) == "/config/zwave_js/dashboard?config_entry=01ZW")
        #expect(elements.entryPanelAddress(ConfigEntry(entryId: "hue", domain: "hue", title: "Hue")) == nil)
        let failed = ConfigEntry(entryId: "01ZW", domain: "zwave_js", title: "Z-Wave", state: .setupRetry)
        #expect(elements.entryPanelAddress(failed) == nil)
    }

    @Test func aDevicesPageGetsSectionsForTheIntegrationsThatHaveSome() {
        let device = ConfigDevice(id: "d", name: "Plug")
        #expect(elements.devicePage(device, ["hue", "zha"]) != nil)
        #expect(elements.devicePage(device, ["mqtt"]) != nil)
        #expect(elements.devicePage(device, ["hue", "esphome"]) == nil)
        #expect(elements.devicePage(device, []) == nil)
    }

    @Test func onlyAnAdministratorGetsAnyOfIt() {
        // The settings pages' own fixture home is not administered by its user.
        var hass = DashboardIntegrationsPreviewFixtures.hass
        hass.user = DashboardUser(id: "user", name: "Guest", isAdmin: false)
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: []),
            describer: DashboardPreviewFixtures.describer
        )
        let elements = DashboardIntegrationElements.integrations(host: DashboardPanelsPreviewHost(context: context))
        #expect(elements.integrationPage("zha", []) == nil)
        #expect(elements.entryPanelAddress(ConfigEntry(entryId: "zha", domain: "zha", title: "Zigbee")) == nil)
        #expect(elements.devicePage(ConfigDevice(id: "d"), ["zha"]) == nil)
    }
}
#endif
