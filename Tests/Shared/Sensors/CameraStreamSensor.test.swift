import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

#if os(iOS) && !targetEnvironment(macCatalyst)
class CameraStreamSensorTests: XCTestCase {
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
    private var server: FakeCameraStreamServer!

    override func setUp() {
        super.setUp()
        privateSettings = PrivateSettingsStore()

        previousServers = Current.servers
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers

        motionDetection = FakeMotionDetectionManager()
        Current.motionDetection = motionDetection
        server = FakeCameraStreamServer()
        Current.cameraStreamServer = server
        SensorEnablementStore.resetForTesting()
    }

    override func tearDown() {
        super.tearDown()

        Current.servers = previousServers
        Current.motionDetection = MotionDetectionManager()
        Current.cameraStreamServer = CameraStreamServer()
        SensorEnablementStore.resetForTesting()
        privateSettings.restore()
        privateSettings = nil
    }

    func testNotAvailable() {
        motionDetection.overrideCanDetectMotion = false

        let promise = CameraStreamSensor(request: request).sensors()
        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? CameraStreamSensor.CameraStreamError, .unavailable)
        }
    }

    func testSettingsDisplayTheirValues() throws {
        motionDetection.overrideCanDetectMotion = true
        server.overrideIsStreaming = false

        let sensors = try hang(CameraStreamSensor(request: request).sensors())
        let values = try displays(of: XCTUnwrap(sensors.first)).map { $0(5) }

        XCTAssertTrue(values.contains("5 fps"))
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

    func testIdle() throws {
        motionDetection.overrideCanDetectMotion = true
        server.overrideIsStreaming = false

        let promise = CameraStreamSensor(request: request).sensors()
        let sensors = try hang(promise)
        XCTAssertEqual(sensors.count, 1)

        XCTAssertEqual(sensors[0].Name, "Camera Stream")
        XCTAssertEqual(sensors[0].UniqueID, "cameraStream")
        XCTAssertEqual(sensors[0].Icon, "mdi:cctv-off")
        XCTAssertEqual(sensors[0].State as? String, "idle")
        XCTAssertEqual(sensors[0].Settings.count, 3)
    }

    func testStreaming() throws {
        motionDetection.overrideCanDetectMotion = true
        server.overrideIsStreaming = true
        server.overrideClientCount = 2
        server.overrideStreamURL = "http://192.168.1.2:8090/"

        let promise = CameraStreamSensor(request: request).sensors()
        let sensors = try hang(promise)
        XCTAssertEqual(sensors.count, 1)

        XCTAssertEqual(sensors[0].Icon, "mdi:cctv")
        XCTAssertEqual(sensors[0].State as? String, "streaming")
        XCTAssertEqual(sensors[0].Attributes?["Port"] as? Int, 8090)
        XCTAssertEqual(sensors[0].Attributes?["Clients"] as? Int, 2)
        XCTAssertEqual(sensors[0].Attributes?["Stream URL"] as? String, "http://192.168.1.2:8090/")
    }

    func testDisabledByDefaultButUserChoiceSticks() throws {
        motionDetection.overrideCanDetectMotion = true

        _ = try hang(CameraStreamSensor(request: request).sensors())
        XCTAssertFalse(Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.cameraStream.rawValue))

        Current.sensors.setEnabledForAllServers(true, forUniqueID: WebhookSensorId.cameraStream.rawValue)
        _ = try hang(CameraStreamSensor(request: request).sensors())
        XCTAssertTrue(Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.cameraStream.rawValue))
    }

    func testSignalerCreated() throws {
        motionDetection.overrideCanDetectMotion = true

        let dependencies = SensorProviderDependencies()
        let provider = CameraStreamSensor(request: .init(
            reason: .trigger("unit-test"),
            dependencies: dependencies,
            location: nil,
            serverVersion: Version()
        ))
        _ = try hang(provider.sensors())

        let signaler: CameraStreamSensorUpdateSignaler? = dependencies.existingSignaler(for: provider)
        XCTAssertNotNil(signaler)
    }

    func testSignalerControlsServer() {
        var didSignal = false
        let signaler = CameraStreamSensorUpdateSignaler(signal: {
            didSignal = true
        })

        signaler.observe()
        XCTAssertEqual(server.setActiveCalls, [true])
        XCTAssertNotNil(server.onStateChange)

        server.onStateChange?()
        XCTAssertTrue(didSignal)

        signaler.stopObserving()
        XCTAssertEqual(server.setActiveCalls, [true, false])
        XCTAssertNil(server.onStateChange)
    }
}

private class FakeMotionDetectionManager: MotionDetectionManager {
    var overrideCanDetectMotion = false
    override var canDetectMotion: Bool { overrideCanDetectMotion }
}

private class FakeCameraStreamServer: CameraStreamServer {
    var overrideIsStreaming = false
    override var isStreaming: Bool { overrideIsStreaming }

    var overrideClientCount = 0
    override var clientCount: Int { overrideClientCount }

    var overrideStreamURL: String?
    override var streamURL: String? { overrideStreamURL }

    var overridePort = 8090
    override var port: Int {
        get { overridePort }
        set { overridePort = newValue }
    }

    var setActiveCalls = [Bool]()
    override func setActive(_ newValue: Bool) {
        setActiveCalls.append(newValue)
    }
}
#endif
