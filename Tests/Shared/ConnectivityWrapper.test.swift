@testable import Shared
import SharedTesting
import XCTest

class ConnectivityWrapperTests: XCTestCase {
    private var previousCurrentNetworkState: (() async -> NetworkState)!
    private var previousLastKnownNetworkState: (() -> NetworkState)!
    private var previousRefreshNetworkInformation: (() async -> Void)!
    private var previousPerformNetworkStateFetch: (() async -> NetworkState)!
    private var previousNetworkFetchTimeout: TimeInterval!
    private var previousSimpleNetworkType: (() -> NetworkType)!
    private var previousEmptyNetworkStateGrace: TimeInterval!
    private var previousDate: (() -> Date)!
    private var previousWiFiIPAddresses: (() -> NetworkInterfaceAddresses)!
    private var previousIsWiFiAddressReportingEnabled: (() -> Bool)!

    /// Alternates between an unreadable read and a populated one so concurrent fetches interleave both.
    private actor FetchResults {
        private var count = 0

        func next() -> Bool {
            count += 1
            return count.isMultiple(of: 2)
        }
    }

    override func setUp() {
        super.setUp()
        previousCurrentNetworkState = Current.connectivity.currentNetworkState
        previousLastKnownNetworkState = Current.connectivity.lastKnownNetworkState
        previousRefreshNetworkInformation = Current.connectivity.refreshNetworkInformation
        previousPerformNetworkStateFetch = Current.connectivity.performNetworkStateFetch
        previousNetworkFetchTimeout = Current.connectivity.networkFetchTimeout
        previousSimpleNetworkType = Current.connectivity.simpleNetworkType
        previousEmptyNetworkStateGrace = Current.connectivity.emptyNetworkStateGrace
        previousDate = Current.date
        previousWiFiIPAddresses = Current.connectivity.wifiIPAddresses
        previousIsWiFiAddressReportingEnabled = Current.connectivity.isWiFiAddressReportingEnabled
        // Stated rather than read from the sensor enablement the app group defaults hold.
        Current.connectivity.isWiFiAddressReportingEnabled = { false }
        Current.connectivity.updateLastKnownNetworkState(NetworkState())
    }

    override func tearDown() {
        Current.connectivity.currentNetworkState = previousCurrentNetworkState
        Current.connectivity.lastKnownNetworkState = previousLastKnownNetworkState
        Current.connectivity.refreshNetworkInformation = previousRefreshNetworkInformation
        Current.connectivity.performNetworkStateFetch = previousPerformNetworkStateFetch
        Current.connectivity.networkFetchTimeout = previousNetworkFetchTimeout
        Current.connectivity.simpleNetworkType = previousSimpleNetworkType
        Current.connectivity.emptyNetworkStateGrace = previousEmptyNetworkStateGrace
        Current.date = previousDate
        Current.connectivity.wifiIPAddresses = previousWiFiIPAddresses
        Current.connectivity.isWiFiAddressReportingEnabled = previousIsWiFiAddressReportingEnabled
        Current.connectivity.updateLastKnownNetworkState(NetworkState())
        super.tearDown()
    }

    func testAddressReportingFollowsWhetherAnyServerWantsTheIPAddressSensor() {
        // The default, which the other tests replace with an answer of their own.
        Current.connectivity.isWiFiAddressReportingEnabled = previousIsWiFiAddressReportingEnabled

        let privateSettings = PrivateSettingsStore()
        let previousServers = Current.servers
        let previousSensors = Current.sensors
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers
        Current.sensors = SensorContainer()
        SensorEnablementStore.resetForTesting()
        defer {
            SensorEnablementStore.resetForTesting()
            Current.sensors = previousSensors
            Current.servers = previousServers
            privateSettings.restore()
        }

        XCTAssertFalse(Current.connectivity.isWiFiAddressReportingEnabled())

        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [WebhookSensorId.connectivityIPAddress.rawValue])

        XCTAssertTrue(Current.connectivity.isWiFiAddressReportingEnabled())
    }

    func testWiFiIPAddressesReaderReadsTheInterfaceTheSystemNamedAsWiFi() {
        var interfacesRead = [String]()
        let reader = ConnectivityWrapper.wifiIPAddressesReader(
            interfaceName: { "en0" },
            readAddresses: { name in
                interfacesRead.append(name)
                return NetworkInterfaceAddresses(ipv4: "192.168.178.27", ipv6: ["2001:db8::1"])
            }
        )

        XCTAssertEqual(reader(), NetworkInterfaceAddresses(ipv4: "192.168.178.27", ipv6: ["2001:db8::1"]))
        XCTAssertEqual(interfacesRead, ["en0"])
    }

    func testWiFiIPAddressesReaderHasNoAddressesWithoutAWiFiInterface() {
        var didRead = false
        let reader = ConnectivityWrapper.wifiIPAddressesReader(
            interfaceName: { nil },
            readAddresses: { _ in
                didRead = true
                return NetworkInterfaceAddresses(ipv4: "192.168.178.27")
            }
        )

        XCTAssertEqual(reader(), NetworkInterfaceAddresses())
        XCTAssertFalse(didRead)
    }

    func testWiFiIPAddressesReaderLooksTheInterfaceUpOnEveryRead() {
        var interfaceName: String? = "en0"
        let reader = ConnectivityWrapper.wifiIPAddressesReader(
            interfaceName: { interfaceName },
            readAddresses: { name in NetworkInterfaceAddresses(ipv4: name == "en0" ? "10.0.0.2" : "10.0.1.2") }
        )

        XCTAssertEqual(reader().ipv4, "10.0.0.2")
        interfaceName = "en1"
        XCTAssertEqual(reader().ipv4, "10.0.1.2")
        interfaceName = nil
        XCTAssertNil(reader().ipv4)
    }

    func testNetworkStateDefaultsAreNil() {
        let state = NetworkState()
        XCTAssertNil(state.ssid)
        XCTAssertNil(state.bssid)
        XCTAssertNil(state.hardwareAddress)
    }

    func testNetworkStateEquality() {
        XCTAssertEqual(
            NetworkState(ssid: "a", bssid: "b", hardwareAddress: "c"),
            NetworkState(ssid: "a", bssid: "b", hardwareAddress: "c")
        )
        XCTAssertNotEqual(NetworkState(ssid: "a"), NetworkState(ssid: "b"))
        XCTAssertNotEqual(NetworkState(bssid: "a"), NetworkState())
        XCTAssertNotEqual(NetworkState(hardwareAddress: "a"), NetworkState())
    }

    func testCurrentWiFiAccessorsReadFreshNetworkState() async {
        Current.connectivity.currentNetworkState = {
            NetworkState(ssid: "some-ssid", bssid: "some-bssid", hardwareAddress: "some-mac")
        }

        let ssid = await Current.connectivity.currentWiFiSSID()
        let bssid = await Current.connectivity.currentWiFiBSSID()
        let hardwareAddress = await Current.connectivity.currentNetworkHardwareAddress()

        XCTAssertEqual(ssid, "some-ssid")
        XCTAssertEqual(bssid, "some-bssid")
        XCTAssertEqual(hardwareAddress, "some-mac")
    }

    func testUpdateLastKnownNetworkStateIsReadableSynchronously() {
        Current.connectivity.updateLastKnownNetworkState(
            NetworkState(ssid: "cached-ssid", bssid: "cached-bssid")
        )

        let state = Current.connectivity.lastKnownNetworkState()
        XCTAssertEqual(state.ssid, "cached-ssid")
        XCTAssertEqual(state.bssid, "cached-bssid")
    }

    func testRefreshNetworkInformationUpdatesLastKnownState() async {
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "fetched-ssid") }

        await Current.connectivity.refreshNetworkInformation()

        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "fetched-ssid")
    }

    func testFetchThatTimesOutPreservesLastKnownState() async {
        Current.connectivity.updateLastKnownNetworkState(
            NetworkState(ssid: "cached-ssid", bssid: "cached-bssid")
        )
        Current.connectivity.networkFetchTimeout = 0.1
        Current.connectivity.performNetworkStateFetch = {
            try? await Task.sleep(nanoseconds: 10 * 1_000_000_000)
            return NetworkState(ssid: "should-not-be-used")
        }

        let state = await Current.connectivity.fetchNetworkState()

        XCTAssertEqual(state.ssid, "cached-ssid")
        XCTAssertEqual(state.bssid, "cached-bssid")
        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "cached-ssid")
    }

    func testFetchThatNeverCompletesTimesOutToLastKnownState() async {
        Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "cached-ssid"))
        Current.connectivity.networkFetchTimeout = 0.1
        Current.connectivity.performNetworkStateFetch = {
            // Simulates NEHotspotNetwork never calling back (seen during background launches).
            try? await Task.sleep(nanoseconds: 60 * 1_000_000_000)
            return NetworkState(ssid: "should-not-be-used")
        }

        let state = await Current.connectivity.fetchNetworkState()

        XCTAssertEqual(state.ssid, "cached-ssid")
    }

    func testFetchCompletingAfterTimeoutDoesNotOverrideLastKnownState() async throws {
        Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "cached-ssid"))
        Current.connectivity.networkFetchTimeout = 0.1
        Current.connectivity.performNetworkStateFetch = {
            try? await Task.sleep(nanoseconds: 500_000_000)
            return NetworkState(ssid: "late-ssid")
        }

        let state = await Current.connectivity.fetchNetworkState()
        XCTAssertEqual(state.ssid, "cached-ssid")

        // The fetch that lost the race must be dropped entirely, not applied after the fact.
        try await Task.sleep(nanoseconds: 1_000_000_000)
        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "cached-ssid")
    }

    func testPathUpdateMovingToAnotherWiFiNetworkPostsConnectivityChange() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home", bssid: "home-bssid") }
        await Current.connectivity.handleNetworkPathUpdate()

        Current.connectivity.currentNetworkState = { NetworkState(ssid: "hotspot", bssid: "hotspot-bssid") }
        let expectation = expectation(
            forNotification: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [expectation], timeout: 1)
        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "hotspot")
    }

    func testPathUpdateOnTheSameNetworkDoesNotPostConnectivityChange() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home", bssid: "home-bssid") }
        await Current.connectivity.handleNetworkPathUpdate()

        let expectation = expectation(
            forNotification: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )
        expectation.isInverted = true

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [expectation], timeout: 0.5)
    }

    func testPathUpdateWithOnlyNewWiFiAddressesPostsAnAddressChangeAndNoConnectivityChange() async {
        Current.connectivity.isWiFiAddressReportingEnabled = { true }
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home", bssid: "home-bssid") }
        Current.connectivity.wifiIPAddresses = { NetworkInterfaceAddresses(ipv4: "192.168.178.27") }
        await Current.connectivity.handleNetworkPathUpdate()

        // The router hands out a new lease; the network itself stays the same.
        Current.connectivity.wifiIPAddresses = { NetworkInterfaceAddresses(ipv4: "192.168.178.28") }
        let addressChange = expectation(
            forNotification: Current.connectivity.wifiAddressesDidChangeNotification(),
            object: nil
        )
        let connectivityChange = expectation(
            forNotification: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )
        connectivityChange.isInverted = true

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [addressChange, connectivityChange], timeout: 0.5)
    }

    func testPathUpdateWithUnchangedWiFiAddressesPostsNoAddressChange() async {
        Current.connectivity.isWiFiAddressReportingEnabled = { true }
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home", bssid: "home-bssid") }
        Current.connectivity.wifiIPAddresses = { NetworkInterfaceAddresses(ipv4: "192.168.178.27") }
        await Current.connectivity.handleNetworkPathUpdate()

        let addressChange = expectation(
            forNotification: Current.connectivity.wifiAddressesDidChangeNotification(),
            object: nil
        )
        addressChange.isInverted = true

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [addressChange], timeout: 0.5)
    }

    func testPathUpdateReadsNoAddressesWhileTheIPAddressSensorIsOff() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home", bssid: "home-bssid") }
        var reads = 0
        Current.connectivity.wifiIPAddresses = {
            reads += 1
            return NetworkInterfaceAddresses(ipv4: "192.168.178.27")
        }
        await Current.connectivity.handleNetworkPathUpdate()

        Current.connectivity.wifiIPAddresses = {
            reads += 1
            return NetworkInterfaceAddresses(ipv4: "192.168.178.28")
        }
        let addressChange = expectation(
            forNotification: Current.connectivity.wifiAddressesDidChangeNotification(),
            object: nil
        )
        addressChange.isInverted = true

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [addressChange], timeout: 0.5)
        XCTAssertEqual(reads, 0)
    }

    func testPathUpdateForgetsTheAddressesItNotedBeforeTheIPAddressSensorWasSwitchedOff() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home", bssid: "home-bssid") }
        Current.connectivity.wifiIPAddresses = { NetworkInterfaceAddresses(ipv4: "192.168.178.27") }
        Current.connectivity.isWiFiAddressReportingEnabled = { true }
        await Current.connectivity.handleNetworkPathUpdate()

        Current.connectivity.isWiFiAddressReportingEnabled = { false }
        await Current.connectivity.handleNetworkPathUpdate()

        // Whatever the device had when it was last watched says nothing about what it has now, so the first
        // update after switching it back on reports addresses again, even if they happen to look the same.
        Current.connectivity.isWiFiAddressReportingEnabled = { true }
        let addressChange = expectation(
            forNotification: Current.connectivity.wifiAddressesDidChangeNotification(),
            object: nil
        )

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [addressChange], timeout: 1)
    }

    func testPathUpdateMovingToAnotherNetworkPostsOnlyTheConnectivityChangeEvenWithNewAddresses() async {
        Current.connectivity.isWiFiAddressReportingEnabled = { true }
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home", bssid: "home-bssid") }
        Current.connectivity.wifiIPAddresses = { NetworkInterfaceAddresses(ipv4: "192.168.178.27") }
        await Current.connectivity.handleNetworkPathUpdate()

        Current.connectivity.currentNetworkState = { NetworkState(ssid: "hotspot", bssid: "hotspot-bssid") }
        Current.connectivity.wifiIPAddresses = { NetworkInterfaceAddresses(ipv4: "172.20.10.2") }
        let connectivityChange = expectation(
            forNotification: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )
        let addressChange = expectation(
            forNotification: Current.connectivity.wifiAddressesDidChangeNotification(),
            object: nil
        )
        addressChange.isInverted = true

        await Current.connectivity.handleNetworkPathUpdate()

        // One notification already makes the sensors refresh; a second one would refresh them twice.
        await fulfillment(of: [connectivityChange, addressChange], timeout: 0.5)
    }

    func testPathUpdateNotifiesEvenWhenAnotherRefreshCachedTheNewNetworkFirst() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home") }
        await Current.connectivity.handleNetworkPathUpdate()

        // Another caller, e.g. a webhook send, refreshed the cache to the new network first.
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "hotspot") }
        Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "hotspot"))

        let expectation = expectation(
            forNotification: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [expectation], timeout: 1)
    }

    func testPathUpdateChangingNetworkTypePostsConnectivityChange() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "home") }
        await Current.connectivity.handleNetworkPathUpdate()

        Current.connectivity.simpleNetworkType = { .cellular }
        Current.connectivity.currentNetworkState = { NetworkState() }
        let expectation = expectation(
            forNotification: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [expectation], timeout: 1)
        XCTAssertNil(Current.connectivity.lastKnownNetworkState().ssid)
    }

    func testFetchThatCompletesUpdatesLastKnownState() async {
        Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "stale-ssid"))
        Current.connectivity.networkFetchTimeout = 5
        Current.connectivity.performNetworkStateFetch = {
            NetworkState(ssid: "fresh-ssid", bssid: "fresh-bssid")
        }

        let state = await Current.connectivity.fetchNetworkState()

        XCTAssertEqual(state.ssid, "fresh-ssid")
        XCTAssertEqual(state.bssid, "fresh-bssid")
        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "fresh-ssid")
    }

    func testEmptyFetchWhileStillOnWiFiKeepsLastKnownNetwork() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.performNetworkStateFetch = { NetworkState(ssid: "home", bssid: "ap-a") }
        _ = await Current.connectivity.fetchNetworkState()

        // Roaming to another access point on the same SSID: NEHotspotNetwork reports nothing while the
        // device re-associates, which must not read as having left the network.
        Current.connectivity.performNetworkStateFetch = { NetworkState() }

        let state = await Current.connectivity.fetchNetworkState()

        XCTAssertEqual(state.ssid, "home")
        XCTAssertEqual(state.bssid, "ap-a")
        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "home")
    }

    func testEmptyFetchOnCellularClearsLastKnownNetwork() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.performNetworkStateFetch = { NetworkState(ssid: "home", bssid: "ap-a") }
        _ = await Current.connectivity.fetchNetworkState()

        Current.connectivity.simpleNetworkType = { .cellular }
        Current.connectivity.performNetworkStateFetch = { NetworkState() }

        let state = await Current.connectivity.fetchNetworkState()

        XCTAssertNil(state.ssid)
        XCTAssertNil(Current.connectivity.lastKnownNetworkState().ssid)
    }

    func testEmptyFetchIsBelievedOnceTheGraceElapses() async {
        var now = Date(timeIntervalSince1970: 1_000_000)
        Current.date = { now }
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.emptyNetworkStateGrace = 60
        Current.connectivity.performNetworkStateFetch = { NetworkState(ssid: "home") }
        _ = await Current.connectivity.fetchNetworkState()

        Current.connectivity.performNetworkStateFetch = { NetworkState() }
        now = now.addingTimeInterval(59)
        let withinGrace = await Current.connectivity.fetchNetworkState()
        XCTAssertEqual(withinGrace.ssid, "home")

        now = now.addingTimeInterval(2)
        let pastGrace = await Current.connectivity.fetchNetworkState()
        XCTAssertNil(pastGrace.ssid)
    }

    func testRepeatedEmptyFetchesDoNotExtendTheGrace() async {
        var now = Date(timeIntervalSince1970: 1_000_000)
        Current.date = { now }
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.emptyNetworkStateGrace = 60
        Current.connectivity.performNetworkStateFetch = { NetworkState(ssid: "home") }
        _ = await Current.connectivity.fetchNetworkState()

        // The grace is measured from the last fetch that actually reported a network, so preserving the
        // cached one must not push the deadline out on every retry.
        Current.connectivity.performNetworkStateFetch = { NetworkState() }
        for _ in 0 ..< 6 {
            now = now.addingTimeInterval(10)
            _ = await Current.connectivity.fetchNetworkState()
        }

        XCTAssertNil(Current.connectivity.lastKnownNetworkState().ssid)
    }

    func testEmptyFetchWithNoPriorNetworkIsBelieved() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.performNetworkStateFetch = { NetworkState() }

        let state = await Current.connectivity.fetchNetworkState()

        XCTAssertNil(state.ssid)
    }

    func testBelievingAnEmptyFetchLeavesNothingForTheGraceToPreserve() async {
        Current.connectivity.simpleNetworkType = { .cellular }
        Current.connectivity.performNetworkStateFetch = { NetworkState() }

        _ = await Current.connectivity.fetchNetworkState()

        // An empty cache must not be held on to as if it were a network worth preserving.
        XCTAssertNil(Current.connectivity.lastPopulatedNetworkStateDateForTests())
    }

    func testConcurrentFetchesNeverLeaveAnEmptyCacheAnchoredToAPopulatedRead() async {
        // The empty result is decided against the cache and written to it under one lock: deciding
        // against one snapshot and writing against another lets an empty fetch land on top of a
        // populated one that arrived in between, leaving the cache empty but still anchored, which
        // makes every later empty read preserve the emptiness.
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.emptyNetworkStateGrace = 0
        let results = FetchResults()
        Current.connectivity.performNetworkStateFetch = {
            await results.next() ? NetworkState() : NetworkState(ssid: "home")
        }

        await withTaskGroup(of: Void.self) { group in
            for _ in 0 ..< 200 {
                group.addTask { _ = await Current.connectivity.fetchNetworkState() }
            }
        }

        let cached = Current.connectivity.lastKnownNetworkState()
        let anchor = Current.connectivity.lastPopulatedNetworkStateDateForTests()
        XCTAssertFalse(cached == NetworkState() && anchor != nil)
    }

    func testRefreshingWhileTheNetworkIsUnreadableKeepsReportingTheSameNetwork() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { await Current.connectivity.fetchNetworkState() }
        Current.connectivity.performNetworkStateFetch = { NetworkState(ssid: "home", bssid: "ap-a") }
        await Current.connectivity.refreshNetworkInformation()

        Current.connectivity.performNetworkStateFetch = { NetworkState() }
        await Current.connectivity.refreshNetworkInformation()

        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "home")
    }

    func testPathUpdateWhileRoamingDoesNotPostConnectivityChange() async {
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.currentNetworkState = { await Current.connectivity.fetchNetworkState() }
        Current.connectivity.performNetworkStateFetch = { NetworkState(ssid: "home", bssid: "ap-a") }
        await Current.connectivity.handleNetworkPathUpdate()

        Current.connectivity.performNetworkStateFetch = { NetworkState() }
        let expectation = expectation(
            forNotification: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )
        expectation.isInverted = true

        await Current.connectivity.handleNetworkPathUpdate()

        await fulfillment(of: [expectation], timeout: 0.5)
        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "home")
    }
}
