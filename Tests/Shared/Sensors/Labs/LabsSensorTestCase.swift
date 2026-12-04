import Foundation
import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

/// Gives each Labs sensor test a fresh `SystemStatusWrapper` to inject into, and puts the real one
/// back afterwards.
class LabsSensorTestCase: XCTestCase {
    let request = SensorProviderRequest(
        reason: .trigger("unit-test"),
        dependencies: .init(),
        location: nil,
        serverVersion: Version()
    )

    private var previousSystemStatus: SystemStatusWrapper!
    private var previousDate: (() -> Date)!
    private var previousSensors: SensorContainer!
    private var previousServers: ServerManager!
    private var privateSettings: PrivateSettingsStore!

    override func setUp() {
        super.setUp()
        previousSystemStatus = Current.systemStatus
        previousDate = Current.date
        previousSensors = Current.sensors
        previousServers = Current.servers
        privateSettings = PrivateSettingsStore()
        Current.systemStatus = SystemStatusWrapper()

        // Every Labs sensor switched on, as some only read the device once a server wants them.
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers
        Current.sensors = SensorContainer()
        SensorEnablementStore.resetForTesting()
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: Array(SensorLabs.sensorIDs))
    }

    override func tearDown() {
        SensorEnablementStore.resetForTesting()
        Current.systemStatus = previousSystemStatus
        Current.date = previousDate
        Current.sensors = previousSensors
        Current.servers = previousServers
        privateSettings.restore()
        privateSettings = nil
        super.tearDown()
    }

    /// Switches a sensor off for every server.
    func disable(_ id: WebhookSensorId) {
        Current.sensors.setEnabledForAllServers(false, forUniqueID: id.rawValue)
    }

    func sensor(_ id: WebhookSensorId, in sensors: [WebhookSensor]) throws -> WebhookSensor {
        try XCTUnwrap(sensors.first { $0.UniqueID == id.rawValue }, "no \(id.rawValue) sensor")
    }
}
