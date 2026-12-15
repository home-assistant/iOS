import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Hosts the kiosk wrapper around the app container: the settings entry in each corner, and the
/// screensaver once kiosk mode asks for it. Also checks that touches anywhere in the window count as
/// activity.
/// Shared state: swaps `Current.database`, `Current.kiosk`, `Current.servers` and `Current.sensors`,
/// and the container registers its coordinator with the scene manager (restored afterwards).
@Suite(.sharedState)
@MainActor
struct KioskViewTests {
    /// Runs `body` with kiosk mode on, read from a database of its own, and puts everything back.
    private func withKioskMode(_ body: (KioskModeManager, DatabaseQueue) async throws -> Void) async throws {
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            var settings = KioskSettings()
            settings.enabled = true
            settings.screensaver.enabled = true
            try settings.insert(db, onConflict: .replace)
        }
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousServers = Current.servers
        let previousSensors = Current.sensors
        let previousCoordinator = Current.sceneManager.appCoordinator.value
        Current.database = { database }
        Current.servers = FakeServerManager(initial: 0)
        Current.sensors = SensorContainer()
        let kiosk = KioskModeManager()
        Current.kiosk = kiosk
        defer {
            Current.kiosk = previousKiosk
            Current.database = previousDatabase
            Current.servers = previousServers
            Current.sensors = previousSensors
            if let previousCoordinator {
                Current.sceneManager.registerAppCoordinator(previousCoordinator)
            }
        }

        try await body(kiosk, database)
    }

    @Test func wrapsTheContainerWithTheEntryAndTheScreensaver() async throws {
        try await withKioskMode { kiosk, database in
            let driver = await SwiftUIScreenDriver.show(
                KioskView(appSettings: AppSettingsPresenter(), showSettings: .constant(false)),
                inNavigationStack: false
            )
            defer { driver.close() }

            for position in KioskCornerPosition.allCases {
                try await database.write { db in
                    var settings = try KioskSettings.fetchOne(db) ?? KioskSettings()
                    settings.settingsEntryPosition = position
                    try settings.update(db)
                }
                await #expect(driver.waitUntil { kiosk.settings.settingsEntryPosition == position })
                await driver.settle()
            }

            kiosk.requestScreensaver(.show)
            await #expect(driver.waitUntil { kiosk.isScreensaverVisible })
            kiosk.requestScreensaver(.hide)
            await #expect(driver.waitUntil { !kiosk.isScreensaverVisible })
        }
    }

    /// With kiosk mode on, the app's root container wraps itself in the kiosk view.
    @Test func theRootContainerSwitchesToKioskMode() async throws {
        let idleTimerDisabled = UIApplication.shared.isIdleTimerDisabled
        defer { UIApplication.shared.isIdleTimerDisabled = idleTimerDisabled }
        try await withKioskMode { kiosk, _ in
            let driver = await SwiftUIScreenDriver.show(
                ConditionalContainerView(appSettings: AppSettingsPresenter()),
                inNavigationStack: false
            )
            defer { driver.close() }
            #expect(kiosk.settings.enabled)
        }
    }

    /// The detector puts a recognizer on its window that reports every touch, without competing
    /// with the window's other recognizers, and takes it away again when it leaves the window.
    @Test func touchesAnywhereInTheWindowCountAsActivity() async throws {
        var activity = 0
        let driver = await SwiftUIScreenDriver.show(
            KioskActivityDetector { activity += 1 }.frame(width: 100, height: 100),
            size: CGSize(width: 200, height: 200),
            inNavigationStack: false
        )
        let window = driver.window
        let recognizers = (window.gestureRecognizers ?? []).filter { $0.delegate != nil && $0.view === window }
        let recognizer = try #require(recognizers.last)

        recognizer.touchesBegan([], with: UIEvent())
        recognizer.touchesMoved([], with: UIEvent())
        #expect(activity == 2)
        #expect(
            recognizer.delegate?
                .gestureRecognizer?(recognizer, shouldRecognizeSimultaneouslyWith: recognizer) == true
        )

        driver.close()
        await driver.settle()
        #expect(!(window.gestureRecognizers ?? []).contains(recognizer))
    }

    @Test func opensKioskSettingsInSeparateWindowOnlyOnMacWithMultipleScenes() {
        #expect(KioskView.shouldOpenSettingsInSeparateWindow(isCatalyst: true, supportsMultipleScenes: true))
        #expect(!KioskView.shouldOpenSettingsInSeparateWindow(isCatalyst: true, supportsMultipleScenes: false))
        #expect(!KioskView.shouldOpenSettingsInSeparateWindow(isCatalyst: false, supportsMultipleScenes: true))
        #expect(!KioskView.shouldOpenSettingsInSeparateWindow(isCatalyst: false, supportsMultipleScenes: false))
    }

    @Test func catalystActivityDetectorTracksHoverAndScrollAndCleansUp() async throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        var activity = 0
        let driver = await SwiftUIScreenDriver.show(
            KioskActivityDetector { activity += 1 }.frame(width: 100, height: 100),
            size: CGSize(width: 200, height: 200),
            inNavigationStack: false
        )
        let window = driver.window
        let detector = try #require(findSubview(ofType: ActivityDetectingView.self, in: window))
        let installedRecognizers = (window.gestureRecognizers ?? []).filter { $0.delegate === detector }
        #expect(installedRecognizers.contains { $0 is UIHoverGestureRecognizer })
        #expect(installedRecognizers.contains { $0 is UIPanGestureRecognizer })

        let scroll = FakePanRecognizer()
        scroll.stubState = .began
        detector.handleScroll(scroll)
        scroll.stubState = .changed
        detector.handleScroll(scroll)
        scroll.stubState = .ended
        detector.handleScroll(scroll)
        #expect(activity == 2)

        let hover = FakeHoverRecognizer()
        hover.stubState = .changed
        hover.stubLocation = CGPoint(x: 10, y: 10)
        detector.handleHover(hover)
        #expect(activity == 2)

        // Sub-threshold movement (< 4 pt) is ignored.
        hover.stubLocation = CGPoint(x: 12, y: 11)
        detector.handleHover(hover)
        #expect(activity == 2)

        // Movement >= 4 pt counts as activity.
        hover.stubLocation = CGPoint(x: 20, y: 10)
        detector.handleHover(hover)
        #expect(activity == 3)

        // Ending resets the anchor; a new hover starts fresh.
        hover.stubState = .ended
        detector.handleHover(hover)
        hover.stubState = .began
        hover.stubLocation = CGPoint(x: 50, y: 50)
        detector.handleHover(hover)
        hover.stubState = .changed
        hover.stubLocation = CGPoint(x: 56, y: 50)
        detector.handleHover(hover)
        #expect(activity == 4)

        let touchRecognizer = try #require(
            installedRecognizers.first { !($0 is UIHoverGestureRecognizer) && !($0 is UIPanGestureRecognizer) }
        )
        touchRecognizer.touchesBegan([], with: UIEvent())
        touchRecognizer.touchesMoved([], with: UIEvent())
        #expect(activity == 6)
        #expect(detector.gestureRecognizer(scroll, shouldRecognizeSimultaneouslyWith: hover))

        driver.close()
        await driver.settle()
        #expect((window.gestureRecognizers ?? []).allSatisfy { $0.delegate !== detector })
    }

    @Test func catalystScreensaverWakeOverlayWakesOnKeyPressAndMouseMovement() async throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        var wakes = 0
        var settings = KioskScreensaverSettings()
        settings.mode = .dim
        let driver = await SwiftUIScreenDriver.show(
            KioskScreensaverView(settings: settings) { wakes += 1 },
            size: CGSize(width: 200, height: 200),
            inNavigationStack: false
        )
        defer { driver.close() }

        let wakeView = try #require(findSubview(ofType: MacInputWakeView.self, in: driver.window))
        #expect(wakeView.canBecomeFirstResponder)
        await LoadTolerantDeadline.mainQueueTurn()

        wakeView.pressesBegan([], with: nil)
        #expect(wakes == 1)

        let hover = FakeHoverRecognizer()
        // First .changed without prior .began only sets the anchor.
        hover.stubState = .changed
        hover.stubLocation = CGPoint(x: 10, y: 10)
        wakeView.handleHover(hover)
        #expect(wakes == 1)

        // Small jitter (< 12 pt) does not wake.
        hover.stubLocation = CGPoint(x: 15, y: 15)
        wakeView.handleHover(hover)
        #expect(wakes == 1)

        // Deliberate movement (>= 12 pt) wakes.
        hover.stubLocation = CGPoint(x: 30, y: 10)
        wakeView.handleHover(hover)
        #expect(wakes == 2)

        // .ended clears the anchor; .began sets a fresh anchor.
        hover.stubState = .ended
        wakeView.handleHover(hover)
        hover.stubState = .began
        hover.stubLocation = CGPoint(x: 100, y: 100)
        wakeView.handleHover(hover)
        hover.stubState = .changed
        hover.stubLocation = CGPoint(x: 120, y: 100)
        wakeView.handleHover(hover)
        #expect(wakes == 3)

        // Trigger updateUIView path as well.
        var updatedWakes = 0
        let overlayDriver = await SwiftUIScreenDriver.show(
            MacInputWakeOverlay { updatedWakes += 1 },
            size: CGSize(width: 100, height: 100),
            inNavigationStack: false
        )
        defer { overlayDriver.close() }
        if let hosting = overlayDriver.window.rootViewController as? UIHostingController<MacInputWakeOverlay> {
            hosting.rootView = MacInputWakeOverlay { updatedWakes += 10 }
            await overlayDriver.settle()
        }
        let hostedWakeView = try #require(findSubview(ofType: MacInputWakeView.self, in: overlayDriver.window))
        hostedWakeView.pressesBegan([], with: nil)
        #expect(updatedWakes > 0)
    }

    private func findSubview<T: UIView>(ofType type: T.Type, in view: UIView) -> T? {
        if let match = view as? T {
            return match
        }
        for subview in view.subviews {
            if let match = findSubview(ofType: type, in: subview) {
                return match
            }
        }
        return nil
    }

    private final class FakeHoverRecognizer: UIHoverGestureRecognizer {
        var stubState: UIGestureRecognizer.State = .possible
        var stubLocation: CGPoint = .zero

        override var state: UIGestureRecognizer.State {
            get { stubState }
            set { stubState = newValue }
        }

        override func location(in view: UIView?) -> CGPoint {
            stubLocation
        }
    }

    private final class FakePanRecognizer: UIPanGestureRecognizer {
        var stubState: UIGestureRecognizer.State = .possible

        override var state: UIGestureRecognizer.State {
            get { stubState }
            set { stubState = newValue }
        }
    }
}
