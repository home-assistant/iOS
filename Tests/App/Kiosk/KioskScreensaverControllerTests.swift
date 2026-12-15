import GRDB
@testable import HomeAssistant
@testable import Shared
import XCTest

@MainActor
final class KioskScreensaverControllerTests: XCTestCase {
    private var database: DatabaseQueue!
    private var previousDatabase: (() -> DatabaseQueue)!
    private var previousSensors: SensorContainer!
    private var kiosk: KioskModeManager!

    override func setUpWithError() throws {
        try super.setUpWithError()

        let database = try DatabaseQueue(path: ":memory:")
        try KioskSettingsTable().createIfNeeded(database: database)
        self.database = database
        previousDatabase = Current.database
        Current.database = { database }
        previousSensors = Current.sensors
        Current.sensors = SensorContainer()
        SensorEnablementStore.resetForTesting()
    }

    override func tearDown() {
        Current.sensors = previousSensors
        Current.database = previousDatabase
        SensorEnablementStore.resetForTesting()
        super.tearDown()
    }

    func testShowCommandActivatesScreensaver() throws {
        let controller = try makeController()

        kiosk.requestScreensaver(.show)

        waitUntil("screensaver active") { controller.isActive }
        XCTAssertTrue(kiosk.isScreensaverVisible)
    }

    func testShowCommandIsIgnoredWhileCameraIsOnDisplay() throws {
        let controller = try makeController()
        kiosk.setCameraOverlayVisible(true)
        pumpMainQueue()

        kiosk.requestScreensaver(.show)
        pumpMainQueue()

        XCTAssertFalse(controller.isActive)
        XCTAssertFalse(kiosk.isScreensaverVisible)
    }

    func testCameraAppearingDismissesActiveScreensaver() throws {
        let controller = try makeController()
        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }

        kiosk.setCameraOverlayVisible(true)

        waitUntil("screensaver dismissed") { !controller.isActive }
        XCTAssertFalse(kiosk.isScreensaverVisible)
    }

    func testScreensaverCanShowAgainOnceCameraIsHidden() throws {
        let controller = try makeController()
        kiosk.setCameraOverlayVisible(true)
        pumpMainQueue()
        kiosk.requestScreensaver(.show)
        pumpMainQueue()
        XCTAssertFalse(controller.isActive)

        kiosk.setCameraOverlayVisible(false)
        pumpMainQueue()
        kiosk.requestScreensaver(.show)

        waitUntil("screensaver active") { controller.isActive }
    }

    func testIdleTimerIsHeldWhileCameraIsOnDisplay() throws {
        let controller = try makeController(timeToStart: .seconds30)
        waitUntil("idle timer armed") { controller.isIdleTimerArmed }

        kiosk.setCameraOverlayVisible(true)
        waitUntil("idle timer held") { !controller.isIdleTimerArmed }

        kiosk.setCameraOverlayVisible(false)
        waitUntil("idle timer re-armed") { controller.isIdleTimerArmed }
    }

    /// Activity restarts the idle timer while the screensaver is off and is ignored while it is on;
    /// turning the screensaver off in settings hides it.
    func testActivityAndDisablingTheScreensaver() throws {
        let controller = try makeController(timeToStart: .seconds30)
        waitUntil("idle timer armed") { controller.isIdleTimerArmed }
        controller.recordActivity()
        XCTAssertTrue(controller.isIdleTimerArmed)

        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }
        controller.recordActivity()
        XCTAssertTrue(controller.isActive)

        // Motion clearing (the only state a simulator reports) restarts the idle timer.
        controller.motionStateDidChange(for: Current.motionDetection)

        try database.write { db in
            var settings = try XCTUnwrap(KioskSettings.fetchOne(db))
            settings.screensaver.enabled = false
            try settings.update(db)
        }
        waitUntil("screensaver hidden") { !controller.isActive }
    }

    #if !targetEnvironment(macCatalyst)
    /// With "Wake on camera motion" on, the controller follows the motion detector: motion holds the
    /// idle timer, clearing re-arms it, motion dismisses a screensaver on screen, and turning the
    /// option off stops following the detector.
    func testCameraMotionCountsAsActivity() throws {
        let previousMotion = Current.motionDetection
        let motion = FakeMotionDetectionManager()
        Current.motionDetection = motion
        defer { Current.motionDetection = previousMotion }

        let controller = try makeController(timeToStart: .seconds30, wakeOnCameraMotion: true)
        XCTAssertEqual(motion.observerCount, 1)
        waitUntil("idle timer armed") { controller.isIdleTimerArmed }

        motion.motion = true
        controller.motionStateDidChange(for: motion)
        XCTAssertFalse(controller.isIdleTimerArmed)
        motion.motion = false
        controller.motionStateDidChange(for: motion)
        XCTAssertTrue(controller.isIdleTimerArmed)

        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }
        motion.motion = true
        controller.motionStateDidChange(for: motion)
        waitUntil("screensaver dismissed") { !controller.isActive }

        try database.write { db in
            var settings = try XCTUnwrap(KioskSettings.fetchOne(db))
            settings.screensaver.wakeOnCameraMotion = false
            try settings.update(db)
        }
        waitUntil("motion detector released") { motion.observerCount == 0 }
    }
    #endif

    // MARK: - Helpers

    /// Dimming goes through the environment's brightness hooks, so it never touches the main screen
    /// directly and restores what it found once the screensaver goes away.
    func testDimmingSetsAndRestoresTheScreenBrightness() throws {
        let previousGet = Current.screenBrightness
        let previousSet = Current.setScreenBrightness
        defer {
            Current.screenBrightness = previousGet
            Current.setScreenBrightness = previousSet
        }
        var brightness: CGFloat = 0.8
        Current.screenBrightness = { brightness }
        Current.setScreenBrightness = { brightness = $0 }
        let controller = try makeController(dimLevel: 0.3)

        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }
        XCTAssertEqual(brightness, 0.3, accuracy: 0.001)

        kiosk.requestScreensaver(.hide)
        waitUntil("screensaver hidden") { !controller.isActive }
        XCTAssertEqual(brightness, 0.8, accuracy: 0.001)
    }

    func testWindowScopedCameraOverlayOnlyAffectsItsOwnScreensaverController() throws {
        try database.write { db in
            var settings = KioskSettings()
            settings.enabled = true
            settings.screensaver.enabled = true
            settings.screensaver.timeToStart = .seconds30
            try settings.insert(db, onConflict: .replace)
        }
        kiosk = KioskModeManager()

        let windowA = NSObject()
        let windowB = NSObject()
        let windowASource = ObjectIdentifier(windowA)
        let windowBSource = ObjectIdentifier(windowB)
        let controllerA = KioskScreensaverController(kiosk: kiosk, cameraOverlaySource: windowASource)
        let controllerB = KioskScreensaverController(kiosk: kiosk, cameraOverlaySource: windowBSource)
        waitUntil("both screensaver controllers loaded settings") {
            controllerA.screensaver.enabled && controllerB.screensaver.enabled
        }

        controllerA.show()
        controllerB.show()
        XCTAssertTrue(controllerA.isActive)
        XCTAssertTrue(controllerB.isActive)

        kiosk.setCameraOverlayVisible(true, source: windowASource)
        waitUntil("window A screensaver dismissed by its own camera") { !controllerA.isActive }

        XCTAssertFalse(controllerA.isActive)
        XCTAssertFalse(controllerA.isIdleTimerArmed)
        XCTAssertTrue(controllerB.isActive)

        kiosk.setCameraOverlayVisible(false, source: windowASource)
        waitUntil("window A idle timer rearmed after camera dismissed") { controllerA.isIdleTimerArmed }
        XCTAssertTrue(controllerB.isActive)

        // Calling setCameraOverlayVisible(false, source:) again is a no-op.
        kiosk.setCameraOverlayVisible(false, source: windowASource)
        XCTAssertFalse(kiosk.isCameraOverlayVisible)

        // Unscoped controller with observeAggregateCameraOverlayWhenUnscoped == false ignores aggregate overlays
        // until bound to its own window source via setCameraOverlaySource(_:).
        let deferredController = KioskScreensaverController(
            kiosk: kiosk,
            observeAggregateCameraOverlayWhenUnscoped: false
        )
        waitUntil("deferred controller loaded settings") { deferredController.screensaver.enabled }
        deferredController.show()
        XCTAssertTrue(deferredController.isActive)

        kiosk.setCameraOverlayVisible(true, source: windowBSource)
        pumpMainQueue(for: 0.1)
        XCTAssertTrue(deferredController.isActive)

        // Binding to window B immediately suppresses the screensaver; setting the same source again is a no-op.
        deferredController.setCameraOverlaySource(windowBSource)
        deferredController.setCameraOverlaySource(windowBSource)
        waitUntil("deferred controller dismissed after binding to window B") { !deferredController.isActive }
        kiosk.setCameraOverlayVisible(false, source: windowBSource)
        _ = (windowA, windowB)
    }

    /// iOS does not always carry out a brightness change: when the screen did not follow the dim request,
    /// the periodic check dims it again, and the original brightness still comes back on dismissal.
    func testPeriodicCheckDimsAgainWhenTheScreenDidNotFollow() throws {
        let screen = FakeScreen(brightness: 0.8, ignoresNextChange: true)
        defer { screen.restore() }
        let controller = try makeController(dimLevel: 0.3, dimCheckInterval: 0.2)

        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }
        waitUntil("dimmed again by the periodic check", timeout: 30) { abs(screen.brightness - 0.3) < 0.001 }

        kiosk.requestScreensaver(.hide)
        waitUntil("screensaver hidden") { !controller.isActive }
        XCTAssertEqual(screen.brightness, 0.8, accuracy: 0.001)
    }

    /// iOS putting the screen back to its earlier brightness while the screensaver is dimmed is caught as
    /// soon as iOS reports the change; once the screensaver is gone, brightness changes are left alone.
    func testScreenPutBackWhileDimmedDimsAgain() throws {
        let screen = FakeScreen(brightness: 0.8, ignoresNextChange: false)
        defer { screen.restore() }
        // Long enough that only the brightness notification can dim the screen again during the test.
        let controller = try makeController(dimLevel: 0.3, dimCheckInterval: 3600)

        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }
        XCTAssertEqual(screen.brightness, 0.3, accuracy: 0.001)

        screen.brightness = 0.8
        NotificationCenter.default.post(name: UIScreen.brightnessDidChangeNotification, object: nil)
        waitUntil("dimmed again after the brightness change", timeout: 30) {
            abs(screen.brightness - 0.3) < 0.001
        }

        kiosk.requestScreensaver(.hide)
        waitUntil("screensaver hidden") { !controller.isActive }
        XCTAssertEqual(screen.brightness, 0.8, accuracy: 0.001)

        screen.brightness = 0.6
        NotificationCenter.default.post(name: UIScreen.brightnessDidChangeNotification, object: nil)
        // A short wait for something that must not happen.
        pumpMainQueue(for: 0.5)
        XCTAssertEqual(screen.brightness, 0.6, accuracy: 0.001)
    }

    /// A brightness set on purpose while the screensaver is dimmed, such as with `kiosk_set_brightness`, is
    /// neither the dim level nor the earlier brightness, so it is kept.
    func testBrightnessSetWhileDimmedIsKept() throws {
        let screen = FakeScreen(brightness: 0.8, ignoresNextChange: false)
        defer { screen.restore() }
        let controller = try makeController(dimLevel: 0.3, dimCheckInterval: 0.2)

        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }
        XCTAssertEqual(screen.brightness, 0.3, accuracy: 0.001)

        screen.brightness = 0.5
        NotificationCenter.default.post(name: UIScreen.brightnessDidChangeNotification, object: nil)
        // A short wait for something that must not happen, spanning several periodic checks.
        pumpMainQueue(for: 1)
        XCTAssertEqual(screen.brightness, 0.5, accuracy: 0.001)
    }

    /// A brightness command while the screensaver is dimmed is kept even when it is the brightness from
    /// before dimming, which the screen being put back otherwise looks like.
    func testBrightnessCommandMatchingEarlierBrightnessIsKept() throws {
        let screen = FakeScreen(brightness: 0.8, ignoresNextChange: false)
        defer { screen.restore() }
        let controller = try makeController(dimLevel: 0.3, dimCheckInterval: 0.2)

        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }
        XCTAssertEqual(screen.brightness, 0.3, accuracy: 0.001)

        kiosk.setScreenBrightness(0.8)
        NotificationCenter.default.post(name: UIScreen.brightnessDidChangeNotification, object: nil)
        // A short wait for something that must not happen, spanning several periodic checks.
        pumpMainQueue(for: 1)
        XCTAssertEqual(screen.brightness, 0.8, accuracy: 0.001)
    }

    /// Dismissing the screensaver keeps a brightness command it got while dimmed, instead of going back to
    /// the brightness from before dimming.
    func testDismissalKeepsBrightnessCommand() throws {
        let screen = FakeScreen(brightness: 0.8, ignoresNextChange: false)
        defer { screen.restore() }
        let controller = try makeController(dimLevel: 0.3, dimCheckInterval: 0.2)

        kiosk.requestScreensaver(.show)
        waitUntil("screensaver active") { controller.isActive }
        XCTAssertEqual(screen.brightness, 0.3, accuracy: 0.001)

        kiosk.setScreenBrightness(0.5)
        pumpMainQueue(for: 0.5)
        XCTAssertEqual(screen.brightness, 0.5, accuracy: 0.001)

        kiosk.requestScreensaver(.hide)
        waitUntil("screensaver hidden") { !controller.isActive }
        XCTAssertEqual(screen.brightness, 0.5, accuracy: 0.001)
    }

    /// Stands in for the screen through the environment's brightness hooks, optionally ignoring the first
    /// change it is asked for, as iOS sometimes does.
    private final class FakeScreen {
        var brightness: CGFloat
        private var ignoresNextChange: Bool
        private let previousGet = Current.screenBrightness
        private let previousSet = Current.setScreenBrightness

        init(brightness: CGFloat, ignoresNextChange: Bool) {
            self.brightness = brightness
            self.ignoresNextChange = ignoresNextChange
            Current.screenBrightness = { [weak self] in self?.brightness ?? 0 }
            Current.setScreenBrightness = { [weak self] level in
                guard let self else { return }
                if self.ignoresNextChange {
                    self.ignoresNextChange = false
                } else {
                    self.brightness = level
                }
            }
        }

        func restore() {
            Current.screenBrightness = previousGet
            Current.setScreenBrightness = previousSet
        }
    }

    private func makeController(
        timeToStart: KioskScreensaverTimeout = .pushNotificationControlled,
        dimLevel: Double? = nil,
        wakeOnCameraMotion: Bool = false,
        dimCheckInterval: TimeInterval = 5
    ) throws -> KioskScreensaverController {
        try database.write { db in
            var settings = KioskSettings()
            settings.enabled = true
            settings.screensaver.enabled = true
            settings.screensaver.timeToStart = timeToStart
            settings.screensaver.wakeOnCameraMotion = wakeOnCameraMotion
            if let dimLevel {
                settings.screensaver.dimEnabled = true
                settings.screensaver.dimLevel = dimLevel
            }
            try settings.insert(db, onConflict: .replace)
        }
        kiosk = KioskModeManager()
        let controller = KioskScreensaverController(kiosk: kiosk, dimCheckInterval: dimCheckInterval)
        waitUntil("screensaver settings applied") { controller.screensaver.enabled }
        return controller
    }

    private func pumpMainQueue(for interval: TimeInterval = 0.2) {
        RunLoop.current.run(until: Date().addingTimeInterval(interval))
    }

    private func waitUntil(_ what: String, timeout: TimeInterval = 5, condition: () -> Bool) {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        XCTAssertTrue(condition(), "timed out waiting for \(what)")
    }
}
