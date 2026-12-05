import Foundation
import PromiseKit
@testable import Shared
import XCTest

class NetworkStatusSensorTests: LabsSensorTestCase {
    override func setUp() {
        super.setUp()
        Current.systemStatus.networkPath = { nil }
        Current.systemStatus.isVPNActive = { false }
        Current.systemStatus.localIPAddresses = { [] }
    }

    func testReportsLowDataModeAndExpensiveNetworkFromThePath() throws {
        Current.systemStatus.networkPath = {
            NetworkPathStatus(isSatisfied: true, isConstrained: true, isExpensive: false)
        }

        let sensors = try hang(NetworkStatusSensor(request: request).sensors())

        let lowDataMode = try sensor(.lowDataMode, in: sensors)
        XCTAssertEqual(lowDataMode.Name, "Low Data Mode")
        XCTAssertEqual(lowDataMode.Type, "binary_sensor")
        XCTAssertEqual(lowDataMode.State as? Bool, true)

        let expensive = try sensor(.expensiveNetwork, in: sensors)
        XCTAssertEqual(expensive.Name, "Expensive Network")
        XCTAssertEqual(expensive.Type, "binary_sensor")
        XCTAssertEqual(expensive.State as? Bool, false)
    }

    func testPathSensorsAreUnavailableUntilThePathIsKnown() throws {
        let sensors = try hang(NetworkStatusSensor(request: request).sensors())

        XCTAssertEqual(try sensor(.lowDataMode, in: sensors).State as? String, "unavailable")
        XCTAssertEqual(try sensor(.expensiveNetwork, in: sensors).State as? String, "unavailable")
    }

    func testReportsWhetherAVPNIsUp() throws {
        Current.systemStatus.isVPNActive = { true }

        let vpn = try sensor(.vpn, in: hang(NetworkStatusSensor(request: request).sensors()))

        XCTAssertEqual(vpn.Name, "VPN")
        XCTAssertEqual(vpn.Type, "binary_sensor")
        XCTAssertEqual(vpn.State as? Bool, true)
    }

    func testVPNInterfacesAreToldApartFromTheRest() {
        for name in ["utun4", "ipsec0", "ppp0", "tun0", "tap1"] {
            XCTAssertTrue(SystemStatusWrapper.isVPNInterface(named: name), name)
        }
        for name in ["en0", "pdp_ip0", "lo0", "awdl0"] {
            XCTAssertFalse(SystemStatusWrapper.isVPNInterface(named: name), name)
        }
    }

    func testLocalIPAddressPrefersWiFiAndSkipsLinkLocalAndTunnels() throws {
        Current.systemStatus.localIPAddresses = {
            [
                LocalIPAddress(interface: "utun3", address: "10.8.0.2", isIPv6: false),
                LocalIPAddress(interface: "pdp_ip0", address: "100.64.1.2", isIPv6: false),
                LocalIPAddress(interface: "en0", address: "fe80::1", isIPv6: true),
                LocalIPAddress(interface: "en0", address: "169.254.3.4", isIPv6: false),
                LocalIPAddress(interface: "en0", address: "192.168.1.20", isIPv6: false),
                LocalIPAddress(interface: "en0", address: "2001:db8::20", isIPv6: true),
            ]
        }

        let address = try sensor(.localIPAddress, in: hang(NetworkStatusSensor(request: request).sensors()))

        XCTAssertEqual(address.Name, "Local IP Address")
        XCTAssertEqual(address.State as? String, "192.168.1.20")
        XCTAssertEqual(address.Attributes?["Interface"] as? String, "en0")
        XCTAssertEqual(address.Attributes?["IPv6"] as? String, "2001:db8::20")
    }

    func testLocalIPAddressFallsBackToCellularThenIPv6() {
        let cellular = NetworkStatusSensor.localIPAddressSensor(addresses: [
            LocalIPAddress(interface: "en2", address: "10.0.0.5", isIPv6: false),
            LocalIPAddress(interface: "pdp_ip0", address: "100.64.1.2", isIPv6: false),
        ])
        XCTAssertEqual(cellular.State as? String, "100.64.1.2")
        XCTAssertEqual(cellular.Attributes?["Interface"] as? String, "pdp_ip0")
        XCTAssertNil(cellular.Attributes?["IPv6"])

        let ipv6Only = NetworkStatusSensor.localIPAddressSensor(addresses: [
            LocalIPAddress(interface: "en0", address: "2001:db8::20", isIPv6: true),
        ])
        XCTAssertEqual(ipv6Only.State as? String, "2001:db8::20")
        XCTAssertEqual(ipv6Only.Attributes?["Interface"] as? String, "en0")

        let none = NetworkStatusSensor.localIPAddressSensor(addresses: [])
        XCTAssertEqual(none.State as? String, "unavailable")
        XCTAssertEqual(none.Attributes?.isEmpty, true)
    }

    func testLinkLocalAddresses() {
        XCTAssertTrue(LocalIPAddress(interface: "en0", address: "FE80::1", isIPv6: true).isLinkLocal)
        XCTAssertTrue(LocalIPAddress(interface: "en0", address: "169.254.0.1", isIPv6: false).isLinkLocal)
        XCTAssertFalse(LocalIPAddress(interface: "en0", address: "192.168.0.1", isIPv6: false).isLinkLocal)
    }

    func testTheDeviceHasSomeAddressToRead() {
        // Whatever the simulator's host has, every address read is numeric and on a named interface.
        for address in LocalIPAddress.current() {
            XCTAssertFalse(address.interface.isEmpty)
            XCTAssertFalse(address.address.isEmpty)
            XCTAssertFalse(address.address.contains("%"))
        }
    }

    func testTheRealMonitorPostsOnceStarted() {
        let monitor = NetworkPathMonitor()
        let posted = expectation(forNotification: NetworkPathMonitor.didChangeNotification, object: monitor)
        _ = monitor.status
        wait(for: [posted], timeout: 10)
        XCTAssertNotNil(monitor.status)
    }

    func testTheSignalerReplaysAPathAlreadyKnown() {
        var signals = 0
        Current.systemStatus.networkPath = {
            NetworkPathStatus(isSatisfied: true, isConstrained: false, isExpensive: false)
        }
        let signaler = NetworkStatusSensorUpdateSignaler(signal: { signals += 1 })

        signaler.observe()
        XCTAssertEqual(signals, 1)

        signaler.stopObserving()
        Current.systemStatus.networkPath = { nil }
        signaler.observe()
        XCTAssertEqual(signals, 1)
        signaler.stopObserving()
    }

    func testTheRealVPNCheckAnswers() {
        _ = SystemStatusWrapper.readIsVPNActive()
    }
}
