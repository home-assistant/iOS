import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

class DeviceSensorTests: XCTestCase {
    /// Enablement is per server, so the device-level observation these cover only starts while
    /// there is a server to report to.
    private var previousServers: ServerManager!
    private var previousSensors: SensorContainer!
    private var previousDevice: DeviceWrapper!
    /// Enablement lives in the app group defaults, which other test processes on the simulator
    /// reset while this class runs.
    private var settingsStore: PrivateSettingsStore!

    override func setUp() {
        super.setUp()

        settingsStore = PrivateSettingsStore()
        previousServers = Current.servers
        previousSensors = Current.sensors
        previousDevice = Current.device
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers
        // The signaler starts observing once the container has produced a display sensor a server
        // wants, so the container is this class's own rather than whatever an earlier one left.
        let sensors = SensorContainer()
        sensors.register(provider: DisplaySensor.self)
        Current.sensors = sensors
        Current.device = DeviceWrapper()
        // Stated rather than inherited: the observation only runs while a server wants the sensor,
        // and what an earlier test left in the shared selection is not this test's premise.
        SensorEnablementStore.resetForTesting()
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [
            WebhookSensorId.displaysCount.rawValue,
            WebhookSensorId.primaryDisplayName.rawValue,
            WebhookSensorId.primaryDisplayId.rawValue,
        ])
    }

    override func tearDown() {
        Current.device = previousDevice
        Current.sensors = previousSensors
        Current.servers = previousServers
        previousDevice = nil
        previousSensors = nil
        previousServers = nil
        settingsStore?.restore()
        settingsStore = nil
        super.tearDown()
    }

    private var request: SensorProviderRequest = .init(
        reason: .trigger("unit-test"),
        dependencies: .init(),
        location: nil,
        serverVersion: Version()
    )

    private func sensors(for screens: [DeviceScreen]) throws -> (
        displays: WebhookSensor,
        primaryName: WebhookSensor,
        primaryID: WebhookSensor
    ) {
        Current.device.screens = { screens }
        let promise = DisplaySensor(request: request).sensors()
        let sensors = try hang(promise)
        XCTAssertEqual(sensors.count, 3)
        return (displays: sensors[0], primaryName: sensors[1], primaryID: sensors[2])
    }

    func testNotAvailable() {
        Current.device.screens = { nil }

        let promise = DisplaySensor(request: request).sensors()
        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? DisplaySensor.DisplayError, .unsupportedPlatform)
        }
    }

    func testSignaler() async throws {
        Current.device.screens = {
            []
        }
        _ = Current.sensors.sensors(reason: .registration, server: ServerFixture.standard)

        let expectation1 = expectation(description: "Observation needs to start")
        let expectation2 = expectation(description: "Signaler should be called")
        let signaler = DisplaySensorUpdateSignaler(signal: {
            expectation2.fulfill()
        })

        signaler.notifyObservation = {
            expectation1.fulfill()
        }

        await fulfillment(of: [expectation1], timeout: 10)

        NotificationCenter.default.post(name: DisplaySensorUpdateSignaler.notificationName, object: nil)

        await fulfillment(of: [expectation2], timeout: 10)

        signaler.stopObserving()
        XCTAssertFalse(signaler.isObserving)
        signaler.stopObserving()
        XCTAssertFalse(signaler.isObserving)
    }

    func testUpdateSignalerCreated() throws {
        // Stated rather than left behind by `testSignaler`: without screens the sensor is
        // unsupported and never gets as far as creating its signaler.
        Current.device.screens = { [] }

        let dependencies = SensorProviderDependencies()
        let provider = DisplaySensor(request: .init(
            reason: .trigger("unit-test"),
            dependencies: dependencies,
            location: nil,
            serverVersion: Version()
        ))
        let promise = provider.sensors()
        _ = try hang(promise)

        let signaler: DisplaySensorUpdateSignaler? = dependencies.existingSignaler(for: provider)
        XCTAssertNotNil(signaler)
    }

    func testNoDisplay() throws {
        let (displays, primaryName, primaryID) = try sensors(for: [])

        XCTAssertEqual(displays.UniqueID, "displays_count")
        XCTAssertEqual(displays.Icon, "mdi:monitor-multiple")
        XCTAssertEqual(displays.Name, "Displays")
        XCTAssertEqual(displays.State as? Int, 0)
        XCTAssertEqual(displays.Attributes?["Display IDs"] as? [String], [])
        XCTAssertEqual(displays.Attributes?["Display Names"] as? [String], [])

        XCTAssertEqual(primaryName.UniqueID, "primary_display_name")
        XCTAssertEqual(primaryName.Icon, "mdi:monitor-star")
        XCTAssertEqual(primaryName.Name, "Primary Display Name")
        XCTAssertEqual(primaryName.State as? String, "None")

        XCTAssertEqual(primaryID.UniqueID, "primary_display_id")
        XCTAssertEqual(primaryID.Icon, "mdi:monitor-star")
        XCTAssertEqual(primaryID.Name, "Primary Display ID")
        XCTAssertEqual(primaryID.State as? String, "None")
    }

    func testOneDisplay() throws {
        let (displays, primaryName, primaryID) = try sensors(for: [.init(identifier: "identifier", name: "name")])

        XCTAssertEqual(displays.UniqueID, "displays_count")
        XCTAssertEqual(displays.Icon, "mdi:monitor-multiple")
        XCTAssertEqual(displays.Name, "Displays")
        XCTAssertEqual(displays.State as? Int, 1)
        XCTAssertEqual(displays.Attributes?["Display IDs"] as? [String], ["identifier"])
        XCTAssertEqual(displays.Attributes?["Display Names"] as? [String], ["name"])

        XCTAssertEqual(primaryName.UniqueID, "primary_display_name")
        XCTAssertEqual(primaryName.Icon, "mdi:monitor-star")
        XCTAssertEqual(primaryName.Name, "Primary Display Name")
        XCTAssertEqual(primaryName.State as? String, "name")

        XCTAssertEqual(primaryID.UniqueID, "primary_display_id")
        XCTAssertEqual(primaryID.Icon, "mdi:monitor-star")
        XCTAssertEqual(primaryID.Name, "Primary Display ID")
        XCTAssertEqual(primaryID.State as? String, "identifier")
    }

    func testTwoDisplay() throws {
        let (displays, primaryName, primaryID) = try sensors(for: [
            .init(identifier: "identifier1", name: "name1"),
            .init(identifier: "identifier2", name: "name2"),
        ])

        XCTAssertEqual(displays.UniqueID, "displays_count")
        XCTAssertEqual(displays.Icon, "mdi:monitor-multiple")
        XCTAssertEqual(displays.Name, "Displays")
        XCTAssertEqual(displays.State as? Int, 2)
        XCTAssertEqual(displays.Attributes?["Display IDs"] as? [String], ["identifier1", "identifier2"])
        XCTAssertEqual(displays.Attributes?["Display Names"] as? [String], ["name1", "name2"])

        XCTAssertEqual(primaryName.UniqueID, "primary_display_name")
        XCTAssertEqual(primaryName.Icon, "mdi:monitor-star")
        XCTAssertEqual(primaryName.Name, "Primary Display Name")
        XCTAssertEqual(primaryName.State as? String, "name1")

        XCTAssertEqual(primaryID.UniqueID, "primary_display_id")
        XCTAssertEqual(primaryID.Icon, "mdi:monitor-star")
        XCTAssertEqual(primaryID.Name, "Primary Display ID")
        XCTAssertEqual(primaryID.State as? String, "identifier1")
    }
}
