#if !targetEnvironment(macCatalyst)
@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The screensaver settings offer waking on camera motion where there is a camera to watch with.
/// Shared state: swaps `Current.database`, `Current.kiosk`, `Current.sensors` and
/// `Current.motionDetection`.
@Suite(.sharedState)
@MainActor
struct KioskScreensaverSettingsViewTests {
    private func withKiosk(_ body: (KioskSettingsViewModel) async throws -> Void) async throws {
        try await SettingsTestDatabase.with({ db in
            var settings = KioskSettings(enabled: true)
            settings.screensaver.enabled = true
            try settings.insert(db, onConflict: .replace)
        }) { _ in
            let previousKiosk = Current.kiosk
            let previousSensors = Current.sensors
            let previousMotion = Current.motionDetection
            Current.sensors = SensorContainer()
            Current.kiosk = KioskModeManager()
            Current.motionDetection = FakeMotionDetectionManager()
            defer {
                Current.kiosk = previousKiosk
                Current.sensors = previousSensors
                Current.motionDetection = previousMotion
            }
            try await body(KioskSettingsViewModel())
        }
    }

    @Test func wakingOnCameraMotionIsOfferedWithACamera() async throws {
        try await withKiosk { viewModel in
            let driver = await SwiftUIScreenDriver.show(KioskScreensaverSettingsView(viewModel: viewModel))
            defer { driver.close() }
            #expect(!viewModel.settings.screensaver.wakeOnCameraMotion)
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains { $0.contains(L10n.Kiosk.Screensaver.wakeOnCameraMotion) })

            await driver.toggleSwitches()

            #expect(viewModel.settings.screensaver.wakeOnCameraMotion)
        }
    }

    @Test func lockOverlayAppearsWhenAuthenticationBecomesRequired() async throws {
        try await withKiosk { viewModel in
            let driver = await SwiftUIScreenDriver.show(KioskScreensaverSettingsView(viewModel: viewModel))
            defer { driver.close() }
            #expect(viewModel.isUnlocked)

            try await Current.database().write { db in
                var updated = try KioskSettings.fetchOne(db) ?? KioskSettings()
                updated.requireAuthentication = true
                try updated.insert(db, onConflict: .replace)
            }

            await #expect(driver.waitUntil { !viewModel.isUnlocked })
            await driver.settle()
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains { $0.contains(L10n.Kiosk.Authentication.unlockButton) })
        }
    }
}
#endif
