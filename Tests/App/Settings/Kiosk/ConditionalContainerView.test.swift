import GRDB
@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The app's root container presents Settings and the server picker as one sheet, sized by what it
/// shows, and in kiosk mode opens the kiosk settings from the kiosk's entry.
/// Shared state: swaps `Current.database`, `Current.kiosk`, `Current.servers` and `Current.sensors`,
/// and the container registers its coordinator with the scene manager (restored afterwards).
@Suite(.sharedState)
@MainActor
struct ConditionalContainerViewTests {
    /// Runs `body` with two loopback servers, kiosk mode as `kioskEnabled` says, read from a database
    /// of its own, and puts everything back.
    private func withWorld(
        kioskEnabled: Bool = false,
        _ body: (KioskModeManager) async throws -> Void
    ) async throws {
        let idleTimerDisabled = UIApplication.shared.isIdleTimerDisabled
        defer { UIApplication.shared.isIdleTimerDisabled = idleTimerDisabled }
        // The frontend asks for the location and local access decisions a fresh server has not made.
        let previousPermissionStatus = Current.location.permissionStatus
        Current.location.permissionStatus = { .authorizedWhenInUse }
        defer { Current.location.permissionStatus = previousPermissionStatus }
        try await LoopbackServers.with(count: 2) { servers, _ in
            for server in servers.all {
                server.update { $0.connection.connectionAccessSecurityLevel = .mostSecure }
            }
            try await SettingsTestDatabase.with({ db in
                var settings = KioskSettings()
                settings.enabled = kioskEnabled
                try settings.insert(db, onConflict: .replace)
            }) { _ in
                let previousKiosk = Current.kiosk
                let previousSensors = Current.sensors
                let previousCoordinator = Current.sceneManager.appCoordinator.value
                Current.sensors = SensorContainer()
                let kiosk = KioskModeManager()
                Current.kiosk = kiosk
                defer {
                    Current.kiosk = previousKiosk
                    Current.sensors = previousSensors
                    if let previousCoordinator {
                        Current.sceneManager.registerAppCoordinator(previousCoordinator)
                    }
                }
                try await body(kiosk)
            }
        }
    }

    private func show(_ presenter: AppSettingsPresenter) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(ConditionalContainerView(appSettings: presenter), inNavigationStack: false)
    }

    /// Waits for an element whose label mentions `text` to be on screen.
    private func waitForLabel(mentioning text: String, in driver: SwiftUIScreenDriver) async -> String? {
        let deadline = Date().addingTimeInterval(10)
        while Date() < deadline {
            if let label = await driver.accessibilityLabels().first(where: { $0.contains(text) }) {
                return label
            }
        }
        return nil
    }

    /// Settings opens full height; dragged down to the medium detent the sheet turns into the server
    /// picker, and pulled back up it shows Settings again.
    @Test func theSheetFollowsItsDetentBetweenSettingsAndThePicker() async throws {
        try await withWorld { _ in
            let presenter = AppSettingsPresenter()
            let driver = await show(presenter)
            defer { driver.close() }

            #expect(driver.presented == nil)
            presenter.presentSettings(zoomingFrom: "settings-button")
            try await #require(driver.waitUntil { driver.presented != nil })
            #expect(presenter.mode == .full)

            presenter.detent = .medium
            await #expect(driver.waitUntil { presenter.mode == .serverSelection })

            presenter.detent = .large
            await #expect(driver.waitUntil { presenter.mode == .full })

            // Closing it asks the frontend to reconnect if it lost its connection meanwhile.
            presenter.isSheetPresented = false
            await driver.settle()
            await driver.dismissPresented()
        }
    }

    /// The picker opened from the frontend's stand-by view hands the server picked in it to whoever
    /// asked.
    @Test func thePickerHandsThePickedServerOver() async throws {
        try await withWorld { _ in
            let presenter = AppSettingsPresenter()
            let driver = await show(presenter)
            defer { driver.close() }

            var picked: [String] = []
            presenter.presentServerSelection(.init(prompt: nil, zoomsFromStandBy: true) { server in
                picked.append(server.info.name)
            })
            try await #require(driver.waitUntil { driver.presented != nil })
            let found = await waitForLabel(mentioning: "Loopback 1", in: driver)
            let server = try #require(found)
            try await #require(driver.tapButton(titled: server))

            await #expect(driver.waitUntil { picked == ["Loopback 1"] })
            await #expect(driver.waitUntil { driver.presented == nil })
        }
    }

    /// The picker's settings button expands the sheet to Settings.
    @Test func thePickersSettingsButtonExpandsToSettings() async throws {
        try await withWorld { _ in
            let presenter = AppSettingsPresenter()
            let driver = await show(presenter)
            defer { driver.close() }

            presenter.presentServerSelection(.init(prompt: nil, zoomsFromStandBy: false) { _ in })
            try await #require(driver.waitUntil { driver.presented != nil })
            #expect(presenter.mode == .serverSelection)
            // The cog is the toolbar button that is not the close button; it reads as its icon.
            try await #require(driver.waitUntil { driver.barButtons.contains { $0.customView != nil } })
            let cog = try #require(driver.barButtons.first { $0.customView != nil }?.accessibilityLabel)
            try await #require(driver.tapButton(titled: cog))

            await #expect(driver.waitUntil { presenter.mode == .full })
            #expect(presenter.isSheetPresented)
        }
    }

    /// In kiosk mode the kiosk's own entry opens the kiosk settings, which close from their toolbar.
    @Test func theKioskEntryOpensTheKioskSettings() async throws {
        try await withWorld(kioskEnabled: true) { kiosk in
            let presenter = AppSettingsPresenter()
            let driver = await show(presenter)
            defer { driver.close() }
            #expect(kiosk.settings.enabled)

            try await #require(driver.tapButton(titled: L10n.Kiosk.title))
            try await #require(driver.waitUntil { driver.presented != nil })
            #expect(!presenter.isSheetPresented)

            await driver.tapBarButton(0)
            await #expect(driver.waitUntil { driver.presented == nil })
        }
    }
}
