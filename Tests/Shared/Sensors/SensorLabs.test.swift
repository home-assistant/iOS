import Foundation
import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

class SensorLabsTests: XCTestCase {
    private var privateSettings: PrivateSettingsStore!
    private var previousTestFlight: Bool!
    private var previousServers: ServerManager!
    private var container: SensorContainer!
    private var server: Server!

    override func setUp() {
        super.setUp()
        privateSettings = PrivateSettingsStore()
        previousTestFlight = Current.isTestFlight
        previousServers = Current.servers
        let servers = FakeServerManager()
        server = servers.addFake()
        Current.servers = servers
        SensorEnablementStore.resetForTesting()
        container = SensorContainer()
        LabsMockProvider.created = 0
        PlainMockProvider.created = 0
    }

    override func tearDown() {
        Current.isTestFlight = previousTestFlight
        Current.servers = previousServers
        SensorEnablementStore.resetForTesting()
        privateSettings.restore()
        privateSettings = nil
        super.tearDown()
    }

    func testTheLabsSensorsAreTheNewOnes() {
        for id in [
            WebhookSensorId.thermalState, .phoneCall, .lowDataMode, .expensiveNetwork, .vpn, .localIPAddress,
            .timeZone, .locale, .appearance, .screenOrientation, .carPlay, .audioOutputDevice, .appleWatch,
            .deviceLocked, .nowPlaying, .nextCalendarEvent,
        ] {
            XCTAssertTrue(SensorLabs.isLabs(uniqueID: id.rawValue), id.rawValue)
        }
        for metric in HealthKitMetric.labsMetrics {
            XCTAssertTrue(SensorLabs.isLabs(uniqueID: metric.uniqueID), metric.uniqueID)
        }
        XCTAssertFalse(SensorLabs.isLabs(uniqueID: WebhookSensorId.focus.rawValue))
        XCTAssertFalse(SensorLabs.isLabs(uniqueID: "health_steps"))
        XCTAssertFalse(SensorLabs.isLabs(uniqueID: nil))
    }

    func testOnlyTestFlightOffersTheLabsSensors() {
        Current.isTestFlight = true
        XCTAssertTrue(SensorLabs.isAvailable)
        XCTAssertTrue(SensorLabs.isOffered(uniqueID: "thermal_state"))
        XCTAssertTrue(SensorLabs.isOffered(uniqueID: "focus"))

        Current.isTestFlight = false
        XCTAssertFalse(SensorLabs.isAvailable)
        XCTAssertFalse(SensorLabs.isOffered(uniqueID: "thermal_state"))
        XCTAssertFalse(SensorLabs.isOffered(uniqueID: "health_mindful_minutes"))
        XCTAssertTrue(SensorLabs.isOffered(uniqueID: "focus"))
        XCTAssertTrue(SensorLabs.isOffered(uniqueID: nil))
    }

    func testOutsideTestFlightTheLabsProvidersDoNotRunAndLabsSensorsAreDropped() throws {
        Current.isTestFlight = false
        container.register(labsProvider: LabsMockProvider.self)
        container.register(provider: PlainMockProvider.self)

        let result = try hang(Promise(container.sensors(reason: .trigger("unit-test"), server: server)))

        XCTAssertEqual(result.sensors.compactMap(\.UniqueID), ["focus"])
        XCTAssertEqual(LabsMockProvider.created, 0)
        XCTAssertEqual(PlainMockProvider.created, 1)
    }

    func testOnTestFlightEverythingIsReported() throws {
        Current.isTestFlight = true
        container.register(labsProvider: LabsMockProvider.self)
        container.register(provider: PlainMockProvider.self)

        let result = try hang(Promise(container.sensors(reason: .trigger("unit-test"), server: server)))

        XCTAssertEqual(Set(result.sensors.compactMap(\.UniqueID)), ["thermal_state", "focus", "health_mindful_minutes"])
        XCTAssertEqual(LabsMockProvider.created, 1)
    }

    func testTheHealthListLeavesOutLabsMetricsOutsideTestFlight() {
        Current.isTestFlight = false
        XCTAssertFalse(HealthKitMetric.offered.contains { SensorLabs.isLabs(uniqueID: $0.uniqueID) })
        XCTAssertTrue(HealthKitMetric.offeredMetrics(in: .mindfulness).isEmpty)
        XCTAssertEqual(HealthKitMetric.offered.count, HealthKitMetric.all.count - HealthKitMetric.labsMetrics.count)

        Current.isTestFlight = true
        XCTAssertEqual(HealthKitMetric.offered, HealthKitMetric.all)
        XCTAssertEqual(HealthKitMetric.offeredMetrics(in: .mindfulness), HealthKitMetric.metrics(in: .mindfulness))
    }

    private final class LabsMockProvider: SensorProvider {
        static var created = 0
        init(request: SensorProviderRequest) {
            Self.created += 1
        }

        func sensors() -> Promise<[WebhookSensor]> {
            .value([WebhookSensor(name: "Thermal State", uniqueID: "thermal_state")])
        }
    }

    /// A provider outside Labs that still reports a Labs sensor, as `HealthKitSensor` does.
    private final class PlainMockProvider: SensorProvider {
        static var created = 0
        init(request: SensorProviderRequest) {
            Self.created += 1
        }

        func sensors() -> Promise<[WebhookSensor]> {
            .value([
                WebhookSensor(name: "Focus", uniqueID: "focus"),
                WebhookSensor(name: "Mindful Minutes", uniqueID: "health_mindful_minutes"),
            ])
        }
    }
}
