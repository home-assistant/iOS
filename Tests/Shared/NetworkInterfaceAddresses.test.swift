import Foundation
@testable import Shared
import XCTest

class NetworkInterfaceAddressesTests: XCTestCase {
    private func ipv6(_ text: String) -> in6_addr {
        var address = in6_addr()
        XCTAssertEqual(inet_pton(AF_INET6, text, &address), 1)
        return address
    }

    func testFormatsIPv4() {
        let address = in_addr(s_addr: UInt32(bigEndian: 0xC0A8_B21B))
        XCTAssertEqual(NetworkInterfaceAddresses.string(from: address), "192.168.178.27")
    }

    func testFormatsIPv6() {
        XCTAssertEqual(NetworkInterfaceAddresses.string(from: ipv6("2001:db8::1")), "2001:db8::1")
    }

    func testLinkLocalCoversTheWholeFe80Prefix() {
        XCTAssertTrue(NetworkInterfaceAddresses.isLinkLocal(ipv6("fe80::1")))
        XCTAssertTrue(NetworkInterfaceAddresses.isLinkLocal(ipv6("febf::1")))
    }

    func testOtherIPv6AddressesAreNotLinkLocal() {
        XCTAssertFalse(NetworkInterfaceAddresses.isLinkLocal(ipv6("fec0::1")))
        XCTAssertFalse(NetworkInterfaceAddresses.isLinkLocal(ipv6("fd00::1")))
        XCTAssertFalse(NetworkInterfaceAddresses.isLinkLocal(ipv6("2001:db8::1")))
    }

    func testReadsAddressesOfExistingInterface() {
        // Every Apple platform, simulators included, has a loopback interface that is always up. It also has
        // a link-local IPv6 address, which has to be left out.
        let addresses = NetworkInterfaceAddresses.read(ofInterface: "lo0")
        XCTAssertEqual(addresses.ipv4, "127.0.0.1")
        XCTAssertFalse(addresses.ipv6.contains { $0.lowercased().hasPrefix("fe80") })
    }

    func testAnInterfaceThatIsUpIsConnected() {
        XCTAssertTrue(NetworkInterfaceAddresses.read(ofInterface: "lo0").isConnected)
    }

    func testAnInterfaceThatDoesNotExistIsNotConnected() {
        XCTAssertFalse(NetworkInterfaceAddresses.read(ofInterface: "no-such-interface").isConnected)
    }

    func testHavingAnAddressMeansBeingConnected() {
        XCTAssertTrue(NetworkInterfaceAddresses(ipv4: "192.168.178.27").isConnected)
        XCTAssertTrue(NetworkInterfaceAddresses(ipv6: ["2001:db8::1"]).isConnected)
        XCTAssertFalse(NetworkInterfaceAddresses().isConnected)
    }

    func testUnknownInterfaceHasNoAddresses() {
        XCTAssertEqual(NetworkInterfaceAddresses.read(ofInterface: "no-such-interface"), NetworkInterfaceAddresses())
    }
}
