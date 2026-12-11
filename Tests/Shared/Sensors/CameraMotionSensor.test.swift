import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

#if os(iOS) && !targetEnvironment(macCatalyst)
class CameraMotionSensorTests: XCTestCase {
    /// The enablement this class resets lives in the app group defaults, which every test process
    /// on the simulator shares; a suite of its own keeps another process's reset out of this one.
    private var privateSettings: PrivateSettingsStore!

    private var request: SensorProviderRequest = .init(
        reason: .trigger("unit-test"),
        dependencies: .init(),
        location: nil,
        serverVersion: Version()
    )

    private var motionDetection: FakeMotionDetectionManager!
    private var previousServers: ServerManager!

    override func setUp() {
        super.setUp()
        privateSettings = PrivateSettingsStore()

        previousServers = Current.servers
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers

        motionDetection = FakeMotionDetectionManager()
        Current.motionDetection = motionDetection
        SensorEnablementStore.resetForTesting()
    }

    override func tearDown() {
        super.tearDown()

        Current.servers = previousServers
        Current.motionDetection = MotionDetectionManager()
        SensorEnablementStore.resetForTesting()
        privateSettings.restore()
        privateSettings = nil
    }

    func testNotAvailable() {
        motionDetection.overrideCanDetectMotion = false

        let promise = CameraMotionSensor(request: request).sensors()
        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? CameraMotionSensor.CameraMotionError, .unavailable)
        }
    }

    func testMotionDetected() throws {
        motionDetection.overrideCanDetectMotion = true
        motionDetection.overrideIsMotionDetected = true

        let promise = CameraMotionSensor(request: request).sensors()
        let sensors = try hang(promise)
        XCTAssertEqual(sensors.count, 1)

        XCTAssertEqual(sensors[0].Name, "Camera Motion")
        XCTAssertEqual(sensors[0].UniqueID, "cameraMotion")
        XCTAssertEqual(sensors[0].Icon, "mdi:motion-sensor")
        XCTAssertEqual(sensors[0].Type, "binary_sensor")
        XCTAssertEqual(sensors[0].State as? Bool, true)
        XCTAssertEqual(sensors[0].Settings.count, 3)
    }

    func testSettingsDisplayTheirValues() throws {
        motionDetection.overrideCanDetectMotion = true

        let sensors = try hang(CameraMotionSensor(request: request).sensors())
        let values = try displays(of: XCTUnwrap(sensors.first)).map { $0(5) }

        XCTAssertEqual(values.count, 3)
        XCTAssertEqual(values[0], "5 fps")
        XCTAssertEqual(values[1], "5 %")
        XCTAssertNotNil(values[2])
    }

    /// The `displayValueFor` of every setting, in order, for whatever kind of control it is.
    private func displays(of sensor: WebhookSensor) -> [(Double?) -> String?] {
        sensor.Settings.compactMap { setting -> ((Double?) -> String?)? in
            switch setting.type {
            case let .stepper(_, _, _, _, _, display), let .slider(_, _, _, _, _, display):
                return display
            case let .options(_, _, _, display):
                return { value in value.flatMap(display) }
            default:
                return nil
            }
        }
    }

    func testNoMotion() throws {
        motionDetection.overrideCanDetectMotion = true
        motionDetection.overrideIsMotionDetected = false

        let promise = CameraMotionSensor(request: request).sensors()
        let sensors = try hang(promise)
        XCTAssertEqual(sensors.count, 1)

        XCTAssertEqual(sensors[0].Icon, "mdi:motion-sensor-off")
        XCTAssertEqual(sensors[0].State as? Bool, false)
    }

    func testDisabledByDefaultButUserChoiceSticks() throws {
        motionDetection.overrideCanDetectMotion = true

        _ = try hang(CameraMotionSensor(request: request).sensors())
        XCTAssertFalse(Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.cameraMotion.rawValue))

        Current.sensors.setEnabledForAllServers(true, forUniqueID: WebhookSensorId.cameraMotion.rawValue)
        _ = try hang(CameraMotionSensor(request: request).sensors())
        XCTAssertTrue(Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.cameraMotion.rawValue))
    }

    func testSignalerCreated() throws {
        motionDetection.overrideCanDetectMotion = true

        let dependencies = SensorProviderDependencies()
        let provider = CameraMotionSensor(request: .init(
            reason: .trigger("unit-test"),
            dependencies: dependencies,
            location: nil,
            serverVersion: Version()
        ))
        _ = try hang(provider.sensors())

        let signaler: CameraMotionSensorUpdateSignaler? = dependencies.existingSignaler(for: provider)
        XCTAssertNotNil(signaler)
    }

    func testSignalerSignalsOnMotionChange() {
        var didSignal = false
        let signaler = CameraMotionSensorUpdateSignaler(signal: {
            didSignal = true
        })

        signaler.motionStateDidChange(for: motionDetection)
        XCTAssertTrue(didSignal)
    }

    func testSignalerControlsCameraObservation() {
        let signaler = CameraMotionSensorUpdateSignaler(signal: {})

        signaler.observe()
        XCTAssertEqual(motionDetection.registerCount, 1)
        XCTAssertEqual(motionDetection.unregisterCount, 0)

        // observe() is idempotent while already observing
        signaler.observe()
        XCTAssertEqual(motionDetection.registerCount, 1)

        signaler.stopObserving()
        XCTAssertEqual(motionDetection.unregisterCount, 1)
    }
}

private class FakeMotionDetectionManager: MotionDetectionManager {
    var overrideCanDetectMotion = false
    override var canDetectMotion: Bool { overrideCanDetectMotion }

    var overrideIsMotionDetected = false
    override var isMotionDetected: Bool { overrideIsMotionDetected }

    var registerCount = 0
    override func register(observer: MotionDetectionObserver) {
        registerCount += 1
    }

    var unregisterCount = 0
    override func unregister(observer: MotionDetectionObserver) {
        unregisterCount += 1
    }
}
#endif
