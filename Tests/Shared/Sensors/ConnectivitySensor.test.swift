import CoreTelephony
import Foundation
import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

#if !targetEnvironment(macCatalyst)
class ConnectivitySensorTests: XCTestCase {
    /// The enablement this class resets lives in the app group defaults, which every test process
    /// on the simulator shares; a suite of its own keeps another process's reset out of this one.
    private var privateSettings: PrivateSettingsStore!

    /// Enablement is per server, so the device-level observation these cover only starts while
    /// there is a server to report to.
    private var previousServers: ServerManager!

    /// The notification names the signaler tests replace, put back in `tearDown()` so they don't outlive the test.
    private var previousConnectivityDidChangeNotification: (() -> Notification.Name)!
    private var previousWiFiAddressesDidChangeNotification: (() -> Notification.Name)!

    override func setUp() {
        super.setUp()
        privateSettings = PrivateSettingsStore()

        previousConnectivityDidChangeNotification = Current.connectivity.connectivityDidChangeNotification
        previousWiFiAddressesDidChangeNotification = Current.connectivity.wifiAddressesDidChangeNotification
        previousServers = Current.servers
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers
        // Stated rather than inherited: the observation only runs while a server wants the sensor,
        // and what an earlier test left in the shared selection is not this test's premise.
        SensorEnablementStore.resetForTesting()
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [
            WebhookSensorId.connectivitySSID.rawValue,
            WebhookSensorId.connectivityBSID.rawValue,
            WebhookSensorId.connectivityIPAddress.rawValue,
            WebhookSensorId.connectivityConnectionType.rawValue,
        ])
    }

    override func tearDown() {
        Current.connectivity.connectivityDidChangeNotification = previousConnectivityDidChangeNotification
        Current.connectivity.wifiAddressesDidChangeNotification = previousWiFiAddressesDidChangeNotification
        previousConnectivityDidChangeNotification = nil
        previousWiFiAddressesDidChangeNotification = nil
        SensorEnablementStore.resetForTesting()
        Current.servers = previousServers
        privateSettings.restore()
        privateSettings = nil
        super.tearDown()
    }

    private func setUp(
        ssid: String?,
        bssid: String?,
        networkType: NetworkType,
        cellularNetworkType: NetworkType?,
        cellular: [String: CTCarrier]? = nil,
        radioTech: [String: String]? = nil,
        hasWiFi: Bool = true,
        networkAttributes: [String: Any] = [:],
        wifiAddresses: NetworkInterfaceAddresses = NetworkInterfaceAddresses()
    ) throws -> (
        ssid: WebhookSensor?,
        bssid: WebhookSensor?,
        ip: WebhookSensor?,
        connection: WebhookSensor?,
        sims: [WebhookSensor]
    ) {
        // The reader is process-wide, so it goes back to what it was once the sensors are built.
        let previousWiFiIPAddresses = Current.connectivity.wifiIPAddresses
        defer { Current.connectivity.wifiIPAddresses = previousWiFiIPAddresses }

        Current.connectivity.hasWiFi = { hasWiFi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: ssid, bssid: bssid) }
        Current.connectivity.simpleNetworkType = { networkType }
        Current.connectivity.cellularNetworkType = { cellularNetworkType ?? networkType }
        Current.connectivity.telephonyCarriers = { cellular }
        Current.connectivity.telephonyRadioAccessTechnology = { radioTech }
        Current.connectivity.networkAttributes = { networkAttributes }
        Current.connectivity.wifiIPAddresses = { wifiAddresses }

        let promise = ConnectivitySensor(request: .init(
            reason: .trigger("unit-test"),
            dependencies: .init(),
            location: nil,
            serverVersion: Version()
        )).sensors()
        let sensors = try hang(promise)

        return (
            ssid: sensors.first(where: { $0.UniqueID == "connectivity_ssid" }),
            bssid: sensors.first(where: { $0.UniqueID == "connectivity_bssid" }),
            ip: sensors.first(where: { $0.UniqueID == "connectivity_ip_address" }),
            connection: sensors.first(where: { $0.UniqueID == "connectivity_connection_type" }),
            sims: sensors.filter {
                $0.UniqueID?.contains("sim") == true || $0.UniqueID?.contains("cellular") == true
            }.sorted(by: { lhs, rhs in (lhs.UniqueID ?? "") < (rhs.UniqueID ?? "") })
        )
    }

    func testSignaler() async throws {
        _ = Current.sensors.sensors(reason: .registration, server: ServerFixture.standard)

        let name: Notification.Name = .init(rawValue: "testSignalerNotification")
        Current.connectivity.connectivityDidChangeNotification = { name }

        let expectation1 = expectation(description: "Observation needs to start")
        let expectation2 = expectation(description: "Connectivity sensor update signaled")
        let signaler = ConnectivitySensorUpdateSignaler(signal: {
            expectation2.fulfill()
        })

        signaler.notifyObservation = {
            expectation1.fulfill()
        }

        await fulfillment(of: [expectation1], timeout: 2)

        NotificationCenter.default.post(name: name, object: nil)

        await fulfillment(of: [expectation2], timeout: 2)
    }

    func testSignalerObservesTheIPAddressSensorAlone() async throws {
        SensorEnablementStore.resetForTesting()
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [WebhookSensorId.connectivityIPAddress.rawValue])
        _ = Current.sensors.sensors(reason: .registration, server: ServerFixture.standard)

        let name: Notification.Name = .init(rawValue: "testIPOnlySignalerNotification")
        Current.connectivity.connectivityDidChangeNotification = { name }

        let observing = expectation(description: "Observation needs to start")
        let signaled = expectation(description: "Connectivity sensor update signaled")
        let signaler = ConnectivitySensorUpdateSignaler(signal: {
            signaled.fulfill()
        })
        signaler.notifyObservation = {
            observing.fulfill()
        }

        await fulfillment(of: [observing], timeout: 2)

        NotificationCenter.default.post(name: name, object: nil)

        await fulfillment(of: [signaled], timeout: 2)
    }

    func testSignalerSignalsWhenOnlyTheWiFiAddressesChange() async throws {
        _ = Current.sensors.sensors(reason: .registration, server: ServerFixture.standard)

        let connectivityName: Notification.Name = .init(rawValue: "testConnectivityNotification")
        let addressesName: Notification.Name = .init(rawValue: "testWiFiAddressesNotification")
        Current.connectivity.connectivityDidChangeNotification = { connectivityName }
        Current.connectivity.wifiAddressesDidChangeNotification = { addressesName }

        let observing = expectation(description: "Observation needs to start")
        let signaled = expectation(description: "Connectivity sensor update signaled")
        let signaler = ConnectivitySensorUpdateSignaler(signal: {
            signaled.fulfill()
        })
        signaler.notifyObservation = {
            observing.fulfill()
        }

        await fulfillment(of: [observing], timeout: 2)

        NotificationCenter.default.post(name: addressesName, object: nil)

        await fulfillment(of: [signaled], timeout: 2)
    }

    func testUpdateSignalerCreated() throws {
        _ = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .noConnection,
            cellularNetworkType: nil,
            hasWiFi: false
        )

        let dependencies = SensorProviderDependencies()
        let provider = ConnectivitySensor(request: .init(
            reason: .trigger("unit-test"),
            dependencies: dependencies,
            location: nil,
            serverVersion: Version()
        ))
        let promise = provider.sensors()
        _ = try hang(promise)

        let signaler: ConnectivitySensorUpdateSignaler? = dependencies.existingSignaler(for: provider)
        XCTAssertNotNil(signaler)
    }

    func testNoWifiAtAll() throws {
        let s = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .noConnection,
            cellularNetworkType: nil,
            hasWiFi: false
        )

        XCTAssertNil(s.ssid)
        XCTAssertNil(s.bssid)
    }

    func testNoWifiNoCellular() throws {
        let s = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .noConnection,
            cellularNetworkType: nil
        )

        XCTAssertEqual(s.ssid?.UniqueID, "connectivity_ssid")
        XCTAssertEqual(s.ssid?.Name, "SSID")
        XCTAssertEqual(s.ssid?.State as? String, "Not Connected")
        XCTAssertEqual(s.ssid?.Icon, "mdi:wifi-off")

        XCTAssertEqual(s.bssid?.UniqueID, "connectivity_bssid")
        XCTAssertEqual(s.bssid?.Name, "BSSID")
        XCTAssertEqual(s.bssid?.State as? String, "Not Connected")
        XCTAssertEqual(s.bssid?.Icon, "mdi:wifi-off")

        XCTAssertEqual(s.connection?.UniqueID, "connectivity_connection_type")
        XCTAssertEqual(s.connection?.Name, "Connection Type")
        XCTAssertEqual(s.connection?.State as? String, "No Connection")
        XCTAssertEqual(s.connection?.Icon, "mdi:sim-off")

        XCTAssertEqual(s.sims.count, 0)
    }

    func testWifiNoCellular() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:a",
            networkType: .wifi,
            cellularNetworkType: nil
        )

        XCTAssertEqual(s.ssid?.UniqueID, "connectivity_ssid")
        XCTAssertEqual(s.ssid?.Name, "SSID")
        XCTAssertEqual(s.ssid?.State as? String, "Bob's Burgers Guest Wi-Fi")
        XCTAssertEqual(s.ssid?.Icon, "mdi:wifi")

        XCTAssertEqual(s.bssid?.UniqueID, "connectivity_bssid")
        XCTAssertEqual(s.bssid?.Name, "BSSID")
        XCTAssertEqual(s.bssid?.State as? String, "ff:ee:dd:cc:bb:0a")
        XCTAssertEqual(s.bssid?.Icon, "mdi:wifi-star")

        XCTAssertEqual(s.connection?.UniqueID, "connectivity_connection_type")
        XCTAssertEqual(s.connection?.Name, "Connection Type")
        XCTAssertEqual(s.connection?.State as? String, "Wi-Fi")
        XCTAssertEqual(s.connection?.Icon, "mdi:wifi")

        XCTAssertEqual(s.sims.count, 0)
    }

    func testIPAddressSensorReportsIPv4AndIPv6Addresses() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses(
                ipv4: "192.168.178.27",
                ipv6: ["2001:db8::1", "2001:db8::2"]
            )
        )

        XCTAssertEqual(s.ip?.UniqueID, "connectivity_ip_address")
        XCTAssertEqual(s.ip?.Name, "IP Address")
        XCTAssertEqual(s.ip?.State as? String, "192.168.178.27")
        XCTAssertEqual(s.ip?.Icon, "mdi:ip-network")
        XCTAssertEqual(s.ip?.Attributes?["IPv4 Address"] as? String, "192.168.178.27")
        XCTAssertEqual(s.ip?.Attributes?["IPv6 Addresses"] as? [String], ["2001:db8::1", "2001:db8::2"])
    }

    func testIPAddressSensorWithOnlyIPv4OmitsIPv6Attribute() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses(ipv4: "192.168.178.27")
        )

        XCTAssertEqual(s.ip?.State as? String, "192.168.178.27")
        XCTAssertEqual(s.ip?.Attributes?["IPv4 Address"] as? String, "192.168.178.27")
        XCTAssertNil(s.ip?.Attributes?["IPv6 Addresses"])
    }

    func testIPAddressSensorWithOnlyIPv6ReportsItAsState() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses(ipv6: ["2001:db8::1"])
        )

        XCTAssertEqual(s.ip?.State as? String, "2001:db8::1")
        XCTAssertNil(s.ip?.Attributes?["IPv4 Address"])
        XCTAssertEqual(s.ip?.Attributes?["IPv6 Addresses"] as? [String], ["2001:db8::1"])
    }

    func testIPAddressSensorWithoutAddressesIsNotConnectedAndClearsItsAttributes() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses()
        )

        XCTAssertEqual(s.ip?.State as? String, "Not Connected")
        XCTAssertEqual(s.ip?.Icon, "mdi:wifi-off")
        // Sent empty rather than left out, so Home Assistant doesn't keep the last address.
        XCTAssertEqual(s.ip?.Attributes?.isEmpty, true)
    }

    func testIPAddressIsReportedWhenSSIDIsUnreadable() throws {
        let s = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses(ipv4: "192.168.178.27")
        )

        XCTAssertEqual(s.ssid?.State as? String, "Not Connected")
        XCTAssertEqual(s.ip?.State as? String, "192.168.178.27")
    }

    func testSSIDSensorCarriesNoAddresses() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses(ipv4: "192.168.178.27", ipv6: ["2001:db8::1"])
        )

        // The SSID sensor was enabled before addresses were reported; they must not ride along with it.
        XCTAssertNil(s.ssid?.Attributes)
        XCTAssertNil(s.bssid?.Attributes)
    }

    func testIPAddressSensorIsNotListedWithoutWiFiHardware() throws {
        let s = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .noConnection,
            cellularNetworkType: nil,
            hasWiFi: false,
            wifiAddresses: NetworkInterfaceAddresses(ipv4: "192.168.178.27")
        )

        XCTAssertNil(s.ip)
    }

    func testBSSIDFormattingWithSingleDigitHex() throws {
        let s = try setUp(
            ssid: "Test Network",
            bssid: "18:e8:29:a7:e9:b",
            networkType: .wifi,
            cellularNetworkType: nil
        )

        XCTAssertEqual(s.bssid?.UniqueID, "connectivity_bssid")
        XCTAssertEqual(s.bssid?.Name, "BSSID")
        XCTAssertEqual(s.bssid?.State as? String, "18:e8:29:a7:e9:0b")
        XCTAssertEqual(s.bssid?.Icon, "mdi:wifi-star")
    }

    func testWifiAndOneCellularWithUnknownInfo() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            cellular: ["1": FakeCTCarrier()]
        )

        XCTAssertEqual(s.ssid?.UniqueID, "connectivity_ssid")
        XCTAssertEqual(s.ssid?.Name, "SSID")
        XCTAssertEqual(s.ssid?.State as? String, "Bob's Burgers Guest Wi-Fi")
        XCTAssertEqual(s.ssid?.Icon, "mdi:wifi")

        XCTAssertEqual(s.bssid?.UniqueID, "connectivity_bssid")
        XCTAssertEqual(s.bssid?.Name, "BSSID")
        XCTAssertEqual(s.bssid?.State as? String, "ff:ee:dd:cc:bb:aa")
        XCTAssertEqual(s.bssid?.Icon, "mdi:wifi-star")

        XCTAssertEqual(s.connection?.UniqueID, "connectivity_connection_type")
        XCTAssertEqual(s.connection?.Name, "Connection Type")
        XCTAssertEqual(s.connection?.State as? String, "Wi-Fi")
        XCTAssertEqual(s.connection?.Icon, "mdi:wifi")

        XCTAssertEqual(s.sims.count, 1)
        XCTAssertEqual(s.sims[0].UniqueID, "connectivity_sim_1")
        XCTAssertEqual(s.sims[0].Name, "SIM 1")
        XCTAssertEqual(s.sims[0].State as? String, "N/A")
        XCTAssertEqual(s.sims[0].Icon, "mdi:sim")
    }

    func testCellularBadRadioTech() throws {
        let s = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .cellular,
            cellularNetworkType: .wwan2g,
            cellular: [
                "1": with(FakeCTCarrier()) {
                    $0.overrideCarrierName = "Cellular1"
                },
            ],
            radioTech: [
                "1": "garbage value",
            ]
        )

        XCTAssertEqual(s.sims.count, 1)
        XCTAssertEqual(s.sims[0].UniqueID, "connectivity_sim_1")
        XCTAssertEqual(s.sims[0].Name, "SIM 1")
        XCTAssertEqual(s.sims[0].State as? String, "Cellular1")
        XCTAssertEqual(s.sims[0].Icon, "mdi:sim")
    }

    func testWifiAndTwoCellular() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: .wwan3g,
            cellular: [
                "1": with(FakeCTCarrier()) {
                    $0.overrideCarrierName = "Cellular1"
                },
                "2": with(FakeCTCarrier()) {
                    $0.overrideCarrierName = "Cellular2"
                },
            ],
            radioTech: [
                "1": CTRadioAccessTechnologyEdge,
                "2": CTRadioAccessTechnologyLTE,
            ]
        )

        XCTAssertEqual(s.ssid?.UniqueID, "connectivity_ssid")
        XCTAssertEqual(s.ssid?.Name, "SSID")
        XCTAssertEqual(s.ssid?.State as? String, "Bob's Burgers Guest Wi-Fi")
        XCTAssertEqual(s.ssid?.Icon, "mdi:wifi")

        XCTAssertEqual(s.bssid?.UniqueID, "connectivity_bssid")
        XCTAssertEqual(s.bssid?.Name, "BSSID")
        XCTAssertEqual(s.bssid?.State as? String, "ff:ee:dd:cc:bb:aa")
        XCTAssertEqual(s.bssid?.Icon, "mdi:wifi-star")

        XCTAssertEqual(s.connection?.UniqueID, "connectivity_connection_type")
        XCTAssertEqual(s.connection?.Name, "Connection Type")
        XCTAssertEqual(s.connection?.State as? String, "Wi-Fi")
        XCTAssertEqual(s.connection?.Icon, "mdi:wifi")

        XCTAssertEqual(s.sims.count, 2)
        XCTAssertEqual(s.sims[0].UniqueID, "connectivity_sim_1")
        XCTAssertEqual(s.sims[0].Name, "SIM 1")
        XCTAssertEqual(s.sims[0].State as? String, "Cellular1")
        XCTAssertEqual(s.sims[0].Icon, "mdi:sim")

        XCTAssertEqual(s.sims[1].UniqueID, "connectivity_sim_2")
        XCTAssertEqual(s.sims[1].Name, "SIM 2")
        XCTAssertEqual(s.sims[1].State as? String, "Cellular2")
        XCTAssertEqual(s.sims[1].Icon, "mdi:sim")
    }

    func testNoWifiOneCellular() throws {
        let s = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .cellular,
            cellularNetworkType: .wwan4g,
            cellular: ["1": with(FakeCTCarrier()) {
                $0.overrideCarrierName = "Dinosaurs"
            }],
            radioTech: ["1": CTRadioAccessTechnologyLTE]
        )

        XCTAssertEqual(s.ssid?.UniqueID, "connectivity_ssid")
        XCTAssertEqual(s.ssid?.Name, "SSID")
        XCTAssertEqual(s.ssid?.State as? String, "Not Connected")
        XCTAssertEqual(s.ssid?.Icon, "mdi:wifi-off")

        XCTAssertEqual(s.bssid?.UniqueID, "connectivity_bssid")
        XCTAssertEqual(s.bssid?.Name, "BSSID")
        XCTAssertEqual(s.bssid?.State as? String, "Not Connected")
        XCTAssertEqual(s.bssid?.Icon, "mdi:wifi-off")

        XCTAssertEqual(s.connection?.UniqueID, "connectivity_connection_type")
        XCTAssertEqual(s.connection?.Name, "Connection Type")
        XCTAssertEqual(s.connection?.State as? String, "Cellular")
        XCTAssertEqual(s.connection?.Icon, "mdi:signal")
        XCTAssertEqual(s.connection?.Attributes?["Cellular Technology"] as? String, "4G")

        XCTAssertEqual(s.sims.count, 1)
        XCTAssertEqual(s.sims[0].UniqueID, "connectivity_sim_1")
        XCTAssertEqual(s.sims[0].Name, "SIM 1")
        XCTAssertEqual(s.sims[0].State as? String, "Dinosaurs")
        XCTAssertEqual(s.sims[0].Icon, "mdi:sim")
    }

    func testEthernetWithoutWiFiHardware() throws {
        let s = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .ethernet,
            cellularNetworkType: nil,
            hasWiFi: false,
            networkAttributes: [
                "key": "value",
            ]
        )

        XCTAssertNil(s.ssid)
        XCTAssertNil(s.bssid)

        XCTAssertEqual(s.connection?.UniqueID, "connectivity_connection_type")
        XCTAssertEqual(s.connection?.Name, "Connection Type")
        XCTAssertEqual(s.connection?.State as? String, "Ethernet")
        XCTAssertEqual(s.connection?.Icon, "mdi:ethernet")
        XCTAssertEqual(s.connection?.Attributes?["key"] as? String, "value")

        XCTAssertTrue(s.sims.isEmpty)
    }

    func testEthernetWithoutWiFiConnected() throws {
        let s = try setUp(
            ssid: nil,
            bssid: nil,
            networkType: .ethernet,
            cellularNetworkType: nil,
            networkAttributes: [
                "key": "value",
            ]
        )

        XCTAssertEqual(s.ssid?.UniqueID, "connectivity_ssid")
        XCTAssertEqual(s.ssid?.Name, "SSID")
        XCTAssertEqual(s.ssid?.State as? String, "Not Connected")
        XCTAssertEqual(s.ssid?.Icon, "mdi:wifi-off")

        XCTAssertEqual(s.bssid?.UniqueID, "connectivity_bssid")
        XCTAssertEqual(s.bssid?.Name, "BSSID")
        XCTAssertEqual(s.bssid?.State as? String, "Not Connected")
        XCTAssertEqual(s.bssid?.Icon, "mdi:wifi-off")

        XCTAssertEqual(s.connection?.UniqueID, "connectivity_connection_type")
        XCTAssertEqual(s.connection?.Name, "Connection Type")
        XCTAssertEqual(s.connection?.State as? String, "Ethernet")
        XCTAssertEqual(s.connection?.Icon, "mdi:ethernet")
        XCTAssertEqual(s.connection?.Attributes?["key"] as? String, "value")

        XCTAssertTrue(s.sims.isEmpty)
    }

    func testEthernetWithWiFiConnected() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .ethernet,
            cellularNetworkType: nil,
            networkAttributes: [
                "key": "value",
            ]
        )

        XCTAssertEqual(s.ssid?.UniqueID, "connectivity_ssid")
        XCTAssertEqual(s.ssid?.Name, "SSID")
        XCTAssertEqual(s.ssid?.State as? String, "Bob's Burgers Guest Wi-Fi")
        XCTAssertEqual(s.ssid?.Icon, "mdi:wifi")

        XCTAssertEqual(s.bssid?.UniqueID, "connectivity_bssid")
        XCTAssertEqual(s.bssid?.Name, "BSSID")
        XCTAssertEqual(s.bssid?.State as? String, "ff:ee:dd:cc:bb:aa")
        XCTAssertEqual(s.bssid?.Icon, "mdi:wifi-star")

        XCTAssertEqual(s.connection?.UniqueID, "connectivity_connection_type")
        XCTAssertEqual(s.connection?.Name, "Connection Type")
        XCTAssertEqual(s.connection?.State as? String, "Ethernet")
        XCTAssertEqual(s.connection?.Icon, "mdi:ethernet")
        XCTAssertEqual(s.connection?.Attributes?["key"] as? String, "value")

        XCTAssertTrue(s.sims.isEmpty)
    }
}

private class FakeCTCarrier: CTCarrier {
    var overrideCarrierName: String?
    var overrideMobileCountryCode: String?
    var overrideMobileNetworkCode: String?
    var overrideIsoCountryCode: String?
    var overrideAllowsVOIP: Bool = false

    override var carrierName: String? { overrideCarrierName }
    override var mobileCountryCode: String? { overrideMobileCountryCode }
    override var mobileNetworkCode: String? { overrideMobileNetworkCode }
    override var isoCountryCode: String? { overrideIsoCountryCode }
    override var allowsVOIP: Bool { overrideAllowsVOIP }
}
#endif
