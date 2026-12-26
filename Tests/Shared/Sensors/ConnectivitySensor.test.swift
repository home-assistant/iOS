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

    /// Signalers register with the container they find in `Current.sensors`, and the app's would keep every
    /// one of them for the rest of the process. These tests get a container of their own.
    private var previousSensors: SensorContainer!

    /// Puts back every connectivity closure a test replaced, so none of them outlives the test.
    private var restoreConnectivity: (() -> Void)!

    override func setUp() {
        super.setUp()
        privateSettings = PrivateSettingsStore()

        let connectivity = Current.connectivity
        let hasWiFi = connectivity.hasWiFi
        let currentNetworkState = connectivity.currentNetworkState
        let simpleNetworkType = connectivity.simpleNetworkType
        let cellularNetworkType = connectivity.cellularNetworkType
        let telephonyCarriers = connectivity.telephonyCarriers
        let telephonyRadioAccessTechnology = connectivity.telephonyRadioAccessTechnology
        let networkAttributes = connectivity.networkAttributes
        let wifiIPAddresses = connectivity.wifiIPAddresses
        let connectivityDidChangeNotification = connectivity.connectivityDidChangeNotification
        let wifiAddressesDidChangeNotification = connectivity.wifiAddressesDidChangeNotification
        let isWiFiAddressReportingEnabled = connectivity.isWiFiAddressReportingEnabled
        restoreConnectivity = {
            connectivity.hasWiFi = hasWiFi
            connectivity.currentNetworkState = currentNetworkState
            connectivity.simpleNetworkType = simpleNetworkType
            connectivity.cellularNetworkType = cellularNetworkType
            connectivity.telephonyCarriers = telephonyCarriers
            connectivity.telephonyRadioAccessTechnology = telephonyRadioAccessTechnology
            connectivity.networkAttributes = networkAttributes
            connectivity.wifiIPAddresses = wifiIPAddresses
            connectivity.connectivityDidChangeNotification = connectivityDidChangeNotification
            connectivity.wifiAddressesDidChangeNotification = wifiAddressesDidChangeNotification
            connectivity.isWiFiAddressReportingEnabled = isWiFiAddressReportingEnabled
        }

        previousServers = Current.servers
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers
        // Stated rather than inherited: the observation only runs while a server wants the sensor,
        // and what an earlier test left in the shared selection is not this test's premise.
        SensorEnablementStore.resetForTesting()
        previousSensors = Current.sensors
        let sensors = SensorContainer()
        sensors.register(provider: ConnectivitySensor.self)
        Current.sensors = sensors
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [
            WebhookSensorId.connectivitySSID.rawValue,
            WebhookSensorId.connectivityBSID.rawValue,
            WebhookSensorId.connectivityIPAddress.rawValue,
            WebhookSensorId.connectivityConnectionType.rawValue,
        ])
    }

    override func tearDown() {
        restoreConnectivity()
        restoreConnectivity = nil
        Current.sensors = previousSensors
        previousSensors = nil
        SensorEnablementStore.resetForTesting()
        Current.servers = previousServers
        privateSettings.restore()
        privateSettings = nil
        super.tearDown()
    }

    /// Registers the sensors and waits for the container to be done with it: its callbacks reach the signalers a
    /// test creates, and one that arrives after `tearDown()` would observe the next test's environment.
    private func registerSensors() async {
        await withCheckedContinuation { continuation in
            Current.sensors.sensors(reason: .registration, server: ServerFixture.standard).done { _ in
                continuation.resume()
            }
        }
    }

    /// Counts what a signaler signals. A notification reaches its observers before `post` returns, so a test
    /// can read this straight after posting, with nothing to wait for.
    private final class SignalCounter: @unchecked Sendable {
        var count = 0
    }

    /// Hands the signaler an update the way the container would, and returns once it has acted on it: the
    /// signaler reads the sensors on the main queue, and what is queued here runs after that.
    private func deliver(_ sensors: [WebhookSensor], to signaler: ConnectivitySensorUpdateSignaler) async {
        signaler.sensorContainer(Current.sensors, didUpdate: SensorObserverUpdate(sensors: Guarantee.value(sensors)))
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async {
                continuation.resume()
            }
        }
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
        wifiAddresses: NetworkInterfaceAddresses = NetworkInterfaceAddresses(),
        wifiAddressesAfterFetch: NetworkInterfaceAddresses? = nil,
        addressReportingEnabled: Bool = true
    ) throws -> (
        ssid: WebhookSensor?,
        bssid: WebhookSensor?,
        ip: WebhookSensor?,
        connection: WebhookSensor?,
        sims: [WebhookSensor]
    ) {
        // What the interface has right now: `wifiAddressesAfterFetch` is what it has once the network
        // information has been fetched, as when the device joined another network in the meantime.
        var currentAddresses = wifiAddresses

        Current.connectivity.hasWiFi = { hasWiFi }
        Current.connectivity.currentNetworkState = {
            if let wifiAddressesAfterFetch {
                currentAddresses = wifiAddressesAfterFetch
            }
            return NetworkState(ssid: ssid, bssid: bssid)
        }
        Current.connectivity.simpleNetworkType = { networkType }
        Current.connectivity.cellularNetworkType = { cellularNetworkType ?? networkType }
        Current.connectivity.telephonyCarriers = { cellular }
        Current.connectivity.telephonyRadioAccessTechnology = { radioTech }
        Current.connectivity.networkAttributes = { networkAttributes }
        Current.connectivity.wifiIPAddresses = {
            XCTAssertTrue(addressReportingEnabled, "Wi-Fi addresses must not be read while reporting is disabled")
            return currentAddresses
        }
        Current.connectivity.isWiFiAddressReportingEnabled = { addressReportingEnabled }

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
        await registerSensors()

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
        // Without this the first enablement write runs the legacy migration, which switches on SSID, BSSID and
        // Connection Type as well and lets the test pass without the IP address branch.
        Current.sensors.resetSensorsForFirstRun()
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [WebhookSensorId.connectivityIPAddress.rawValue])
        await registerSensors()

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

    func testSignalerIgnoresWiFiAddressChangesWhileTheIPAddressSensorIsOff() async throws {
        SensorEnablementStore.resetForTesting()
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [WebhookSensorId.connectivitySSID.rawValue])
        await registerSensors()

        let connectivityName: Notification.Name = .init(rawValue: "testSSIDOnlyConnectivityNotification")
        let addressesName: Notification.Name = .init(rawValue: "testSSIDOnlyWiFiAddressesNotification")
        Current.connectivity.connectivityDidChangeNotification = { connectivityName }
        Current.connectivity.wifiAddressesDidChangeNotification = { addressesName }

        let observing = expectation(description: "Observation needs to start")
        let signaled = expectation(description: "Connectivity sensor update signaled")
        signaled.isInverted = true
        let signaler = ConnectivitySensorUpdateSignaler(signal: {
            signaled.fulfill()
        })
        signaler.notifyObservation = {
            observing.fulfill()
        }

        await fulfillment(of: [observing], timeout: 2)

        NotificationCenter.default.post(name: addressesName, object: nil)

        await fulfillment(of: [signaled], timeout: 0.5)
    }

    func testSignalerIgnoresAnAddressChangeOnceTheIPAddressSensorWasSwitchedOff() async throws {
        await registerSensors()

        let connectivityName: Notification.Name = .init(rawValue: "testSwitchedOffConnectivityNotification")
        let addressesName: Notification.Name = .init(rawValue: "testSwitchedOffWiFiAddressesNotification")
        Current.connectivity.connectivityDidChangeNotification = { connectivityName }
        Current.connectivity.wifiAddressesDidChangeNotification = { addressesName }

        let observing = expectation(description: "Observation needs to start")
        let signaled = expectation(description: "Connectivity sensor update signaled")
        signaled.isInverted = true
        let signaler = ConnectivitySensorUpdateSignaler(signal: {
            signaled.fulfill()
        })
        signaler.notifyObservation = {
            observing.fulfill()
        }

        await fulfillment(of: [observing], timeout: 2)

        // Straight into the store, which doesn't tell the signaler: what it was told when it started
        // observing is out of date by the time the notification arrives.
        for server in Current.servers.all {
            SensorEnablementStore().setEnabled(
                false,
                forUniqueID: WebhookSensorId.connectivityIPAddress.rawValue,
                forServer: server.identifier
            )
        }
        NotificationCenter.default.post(name: addressesName, object: nil)

        await fulfillment(of: [signaled], timeout: 0.5)
    }

    func testSignalerSignalsWhenOnlyTheWiFiAddressesChange() async throws {
        await registerSensors()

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

    func testSignalerStopsWatchingAddressesOnceTheIPAddressSensorIsNoLongerReported() async throws {
        await registerSensors()

        let connectivityName: Notification.Name = .init(rawValue: "testDroppedAddressesConnectivityNotification")
        let addressesName: Notification.Name = .init(rawValue: "testDroppedAddressesWiFiAddressesNotification")
        Current.connectivity.connectivityDidChangeNotification = { connectivityName }
        Current.connectivity.wifiAddressesDidChangeNotification = { addressesName }

        let observing = expectation(description: "Observation needs to start")
        let signals = SignalCounter()
        let signaler = ConnectivitySensorUpdateSignaler(signal: {
            signals.count += 1
        })
        signaler.notifyObservation = {
            observing.fulfill()
        }

        await fulfillment(of: [observing], timeout: 2)

        // The selection still has the IP address sensor on, so only the signaler having stopped watching for
        // addresses keeps it from reacting to one.
        await deliver([WebhookSensor(
            name: "SSID",
            uniqueID: WebhookSensorId.connectivitySSID.rawValue
        )], to: signaler)

        NotificationCenter.default.post(name: addressesName, object: nil)
        XCTAssertEqual(signals.count, 0)

        // The network itself is still watched.
        NotificationCenter.default.post(name: connectivityName, object: nil)
        XCTAssertEqual(signals.count, 1)
    }

    func testSignalerStopsWatchingEverythingOnceNoConnectivitySensorIsReported() async throws {
        await registerSensors()

        let connectivityName: Notification.Name = .init(rawValue: "testNothingReportedConnectivityNotification")
        let addressesName: Notification.Name = .init(rawValue: "testNothingReportedWiFiAddressesNotification")
        Current.connectivity.connectivityDidChangeNotification = { connectivityName }
        Current.connectivity.wifiAddressesDidChangeNotification = { addressesName }

        let observing = expectation(description: "Observation needs to start")
        let signals = SignalCounter()
        let signaler = ConnectivitySensorUpdateSignaler(signal: {
            signals.count += 1
        })
        signaler.notifyObservation = {
            observing.fulfill()
        }

        await fulfillment(of: [observing], timeout: 2)

        await deliver([], to: signaler)

        NotificationCenter.default.post(name: addressesName, object: nil)
        NotificationCenter.default.post(name: connectivityName, object: nil)
        XCTAssertEqual(signals.count, 0)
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

    func testIPAddressSensorIsListedButReadsNothingWhileNoServerWantsIt() throws {
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses(ipv4: "192.168.178.27", ipv6: ["2001:db8::1"]),
            addressReportingEnabled: false
        )

        // Listed, so there is a switch to turn on; an address in it would mean it was read.
        XCTAssertEqual(s.ip?.UniqueID, "connectivity_ip_address")
        XCTAssertEqual(s.ip?.State as? String, "unavailable")
        XCTAssertNil(s.ip?.Attributes)
    }

    func testIPAddressSensorWithOnlyLinkLocalAddressesIsStillConnected() throws {
        // Link-local addresses are left out, which leaves a connected interface with nothing to report.
        let s = try setUp(
            ssid: "Bob's Burgers Guest Wi-Fi",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses(isConnected: true)
        )

        XCTAssertEqual(s.ip?.State as? String, "No Address")
        XCTAssertEqual(s.ip?.Icon, "mdi:ip-network-outline")
        XCTAssertEqual(s.ip?.Attributes?.isEmpty, true)
    }

    func testIPAddressSensorReadsTheAddressesOnceTheNetworkInformationIsFetched() throws {
        let s = try setUp(
            ssid: "hotspot",
            bssid: "ff:ee:dd:cc:bb:aa",
            networkType: .wifi,
            cellularNetworkType: nil,
            wifiAddresses: NetworkInterfaceAddresses(ipv4: "192.168.178.27"),
            wifiAddressesAfterFetch: NetworkInterfaceAddresses(ipv4: "172.20.10.2")
        )

        XCTAssertEqual(s.ip?.State as? String, "172.20.10.2")
        XCTAssertEqual(s.ip?.Attributes?["IPv4 Address"] as? String, "172.20.10.2")
    }

    /// Runs overlap, and the container numbers each by when it began. An older run that finishes last has to
    /// carry the address the device has by then, not the one it had when the run began.
    func testIPAddressOfAnOlderRunThatFinishesLastIsNotStale() async throws {
        // Everything but the two closures below is stubbed here. Configure the baseline without
        // synchronously blocking the Promise from this async test.
        Current.connectivity.hasWiFi = { true }
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.cellularNetworkType = { .wifi }
        Current.connectivity.telephonyCarriers = { nil }
        Current.connectivity.telephonyRadioAccessTechnology = { nil }
        Current.connectivity.networkAttributes = { [:] }
        Current.connectivity.wifiIPAddresses = { NetworkInterfaceAddresses() }
        Current.connectivity.isWiFiAddressReportingEnabled = { true }

        var address = "192.168.178.27"
        var fetches = 0
        let gate = FetchGate()
        // Whatever happens below, nothing is left waiting on the gate once the test is over.
        addTeardownBlock { gate.open() }
        let firstFetchStarted = expectation(description: "The older run is waiting on its fetch")
        Current.connectivity.wifiIPAddresses = { NetworkInterfaceAddresses(ipv4: address) }
        Current.connectivity.currentNetworkState = {
            fetches += 1
            if fetches == 1 {
                firstFetchStarted.fulfill()
                await gate.wait()
            }
            return NetworkState(ssid: "home", bssid: "home-bssid")
        }

        func run() -> Promise<[WebhookSensor]> {
            ConnectivitySensor(request: .init(
                reason: .trigger("unit-test"),
                dependencies: .init(),
                location: nil,
                serverVersion: Version()
            )).sensors()
        }

        let older = run()
        let waited = await XCTWaiter().fulfillment(of: [firstFetchStarted], timeout: 5)
        guard waited == .completed else {
            // Let the run finish rather than leave it suspended, and fail here instead of hanging below.
            gate.open()
            XCTFail("The older run never started its fetch")
            return
        }

        // The device moves on while the older run waits, and a newer run finishes first.
        address = "192.168.178.28"
        let newerSensors = try await run().asyncValue()
        gate.open()
        let olderSensors = try await older.asyncValue()

        let uniqueID = WebhookSensorId.connectivityIPAddress.rawValue
        XCTAssertEqual(newerSensors.first { $0.UniqueID == uniqueID }?.State as? String, "192.168.178.28")
        XCTAssertEqual(olderSensors.first { $0.UniqueID == uniqueID }?.State as? String, "192.168.178.28")
    }

    /// Holds a fetch until `open()`, and lets every fetch through once it has been opened, whichever of the two
    /// happens first.
    private final class FetchGate {
        private let lock = NSLock()
        private var continuation: CheckedContinuation<Void, Never>?
        private var isOpen = false

        func wait() async {
            await withCheckedContinuation { continuation in
                lock.lock()
                if isOpen {
                    lock.unlock()
                    continuation.resume()
                } else {
                    self.continuation = continuation
                    lock.unlock()
                }
            }
        }

        func open() {
            lock.lock()
            isOpen = true
            let continuation = continuation
            self.continuation = nil
            lock.unlock()
            continuation?.resume()
        }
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

    func testRadioTechnologiesAreNamed() {
        let expected: [String: String] = [
            CTRadioAccessTechnologyGPRS: "General Packet Radio Service (GPRS)",
            CTRadioAccessTechnologyEdge: "Enhanced Data rates for GSM Evolution (EDGE)",
            CTRadioAccessTechnologyCDMA1x: "Code Division Multiple Access (CDMA 1X)",
            CTRadioAccessTechnologyWCDMA: "Wideband Code Division Multiple Access (WCDMA)",
            CTRadioAccessTechnologyHSDPA: "High Speed Downlink Packet Access (HSDPA)",
            CTRadioAccessTechnologyHSUPA: "High Speed Uplink Packet Access (HSUPA)",
            CTRadioAccessTechnologyCDMAEVDORev0:
                "Code Division Multiple Access Evolution-Data Optimized Revision 0 (CDMA EV-DO Rev. 0)",
            CTRadioAccessTechnologyCDMAEVDORevA:
                "Code Division Multiple Access Evolution-Data Optimized Revision A (CDMA EV-DO Rev. A)",
            CTRadioAccessTechnologyCDMAEVDORevB:
                "Code Division Multiple Access Evolution-Data Optimized Revision B (CDMA EV-DO Rev. B)",
            CTRadioAccessTechnologyeHRPD: "High Rate Packet Data (HRPD)",
            CTRadioAccessTechnologyLTE: "Long-Term Evolution (LTE)",
            CTRadioAccessTechnologyNR: "5G",
            CTRadioAccessTechnologyNRNSA: "5G Non-Standalone",
        ]
        for (technology, name) in expected {
            XCTAssertEqual(ConnectivitySensor.getRadioTechName(technology), name, technology)
        }
        XCTAssertNil(ConnectivitySensor.getRadioTechName("CTRadioAccessTechnologyUnknown"))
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
