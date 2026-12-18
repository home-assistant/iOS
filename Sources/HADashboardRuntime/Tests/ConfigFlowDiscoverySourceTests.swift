@testable import HADashboardRuntime
import Testing

/// The sources that count as "a device was discovered" are the frontend's `DISCOVERY_SOURCES`,
/// spelled the way the server sends them.
struct ConfigFlowDiscoverySourceTests {
    @Test func theSourcesAreSpelledAsTheServerSendsThem() {
        let discoveries = ConfigFlowDiscoverySource.allCases.filter(\.isDiscovery).map(\.rawValue)
        #expect(discoveries.sorted() == [
            "bluetooth", "dhcp", "discovery", "hardware", "hassio", "homekit", "integration_discovery", "mqtt",
            "ssdp", "usb", "zeroconf",
        ])
    }

    @Test(arguments: ["bluetooth", "integration_discovery", "zeroconf"])
    func aDiscoverySourceIsADiscovery(source: String) {
        #expect(ConfigFlowDiscoverySource(source: source).isDiscovery)
    }

    @Test(arguments: ["user", "import", "reauth", "reconfigure", "", "something_new"])
    func aFlowStartedAnotherWayIsNotADiscovery(source: String) {
        #expect(ConfigFlowDiscoverySource(source: source) == .unknown)
        #expect(!ConfigFlowDiscoverySource(source: source).isDiscovery)
    }

    @Test func aFlowWithNoSourceIsNotADiscovery() {
        #expect(!ConfigFlowDiscoverySource(source: nil).isDiscovery)
    }
}
