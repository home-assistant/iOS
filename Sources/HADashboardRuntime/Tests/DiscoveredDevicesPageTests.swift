import Foundation
@testable import HADashboardRuntime
import Testing

/// Which flows are discovered devices, and what each is called.
struct DiscoveredDevicesPageTests {
    private func integrationName(_ domain: String) -> String {
        ["hue": "Philips Hue", "shelly": "Shelly", "cast": "Google Cast"][domain] ?? domain
    }

    @Test func onlyAFlowAnIntegrationStartedOnItsOwnIsADiscoveredDevice() {
        let discovered: HADashboardValue = [
            "flow_id": "1",
            "handler": "hue",
            "context": [
                "source": "zeroconf",
                "unique_id": "001788",
                "title_placeholders": ["name": "Hue Bridge"],
                "configuration_url": "http://192.168.0.10",
            ],
        ]
        let byTheUser: HADashboardValue = ["flow_id": "2", "handler": "hue", "context": ["source": "user"]]

        #expect(DiscoveredFlow(value: discovered) == DiscoveredFlow(
            flowId: "1",
            handler: "hue",
            source: .zeroconf,
            uniqueId: "001788",
            titlePlaceholders: ["name": "Hue Bridge"],
            configurationURL: URL(string: "http://192.168.0.10")
        ))
        #expect(DiscoveredFlow(value: byTheUser) == nil)
    }

    @Test func aDeviceIsCalledByItsIntegrationsFlowTitleThenItsNameThenItsIntegration() {
        let flows = [
            DiscoveredFlow(flowId: "1", handler: "shelly", source: .zeroconf, titlePlaceholders: ["name": "Plug S"]),
            DiscoveredFlow(flowId: "2", handler: "hue", source: .zeroconf, titlePlaceholders: ["host": "10.0.0.2"]),
            DiscoveredFlow(flowId: "3", handler: "cast", source: .zeroconf),
        ]
        let page = DiscoveredDevicesPage(
            flows: flows,
            translations: ["component.hue.config.flow_title": "Hue Bridge ({host})"],
            integrationName: integrationName
        )

        #expect(page.rows.map(\.title) == ["Google Cast", "Hue Bridge (10.0.0.2)", "Plug S"])
        #expect(page.rows.map(\.integration) == ["Google Cast", "Philips Hue", "Shelly"])
    }

    @Test func onlyADeviceThatSaysWhichItIsCanBeIgnored() {
        #expect(DiscoveredFlow(flowId: "1", handler: "hue", source: .ssdp, uniqueId: "a").canBeIgnored)
        #expect(!DiscoveredFlow(flowId: "2", handler: "hue", source: .ssdp).canBeIgnored)
    }
}
