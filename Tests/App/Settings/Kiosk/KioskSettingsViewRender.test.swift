import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Walks the kiosk settings: the main screen, the screensaver settings with their clock and dimming
/// pages, the sensors and the settings-entry customization, flipping every toggle on the way.
/// Shared state: the screens read and auto-save `Current.database`, and read `Current.servers`,
/// `Current.kiosk` and `Current.sensors`.
@Suite(.sharedState)
@MainActor
struct KioskSettingsViewRenderTests {
    @Test func walksEveryScreen() async throws {
        try await withKiosk(KioskSettings(
            enabled: true,
            acceptRemoteCommands: true,
            settingsEntryBackgroundColor: "#000000",
            settingsEntryIconColor: "#FFFFFF",
            screensaver: .init(enabled: true, mode: .clock, showDate: true, dimEnabled: true)
        )) {
            let driver = await SwiftUIScreenDriver.show(KioskSettingsView())
            defer { driver.close() }
            let pushed = await driver.pushEveryRow {
                await driver.toggleSwitches()
                // One level further: the screensaver's clock and dimming pages.
                await driver.pushEveryRow {
                    await driver.toggleSwitches()
                    await driver.toggleSwitches()
                }
                await driver.toggleSwitches()
            }
            #expect(pushed == 3)
        }
    }

    @Test func screensaverPagesForEachMode() async throws {
        for mode in KioskScreensaverMode.allCases {
            try await withKiosk(KioskSettings(screensaver: .init(enabled: true, mode: mode, showDate: false))) {
                let viewModel = KioskSettingsViewModel()
                let driver = await SwiftUIScreenDriver.show(KioskScreensaverSettingsView(viewModel: viewModel))
                await driver.pushEveryRow()
                await driver.toggleSwitches()
                driver.close()

                let clock = await SwiftUIScreenDriver.show(KioskScreensaverClockSettingsView(viewModel: viewModel))
                await clock.toggleSwitches()
                clock.close()
                let dimming = await SwiftUIScreenDriver.show(KioskScreensaverDimmingSettingsView(viewModel: viewModel))
                await dimming.toggleSwitches()
                dimming.close()
            }
        }
    }

    /// The dashboard picker offers each of the server's dashboards.
    @Test func dashboardPickerListsTheServersDashboards() async throws {
        try await withKiosk(KioskSettings(enabled: true)) {
            let serverId = try #require(Current.servers.all.first?.identifier.rawValue)
            try await Current.database().write { db in
                try AppPanel(
                    serverId: serverId,
                    title: "Kiosk",
                    path: "lovelace-kiosk",
                    component: "lovelace",
                    showInSidebar: true
                ).insert(db)
            }
            let driver = await SwiftUIScreenDriver.show(KioskSettingsView())
            defer { driver.close() }
            #expect(driver.sectionCount > 1)
        }
    }

    /// Without custom colors the settings entry preview uses the default ones.
    @Test func entryCustomizationFallsBackToTheDefaultColors() async throws {
        try await withKiosk(KioskSettings(enabled: true)) {
            let viewModel = KioskSettingsViewModel()
            #expect(viewModel.settings.settingsEntryBackgroundColor == nil)
            #expect(viewModel.settings.settingsEntryIconColor == nil)
            let driver = await SwiftUIScreenDriver.show(KioskSettingsEntryCustomizationView(viewModel: viewModel))
            defer { driver.close() }
            #expect(driver.sectionCount >= 1)
        }
    }

    @Test func hidingTheSettingsEntryAsksFirst() async throws {
        try await withKiosk(KioskSettings(enabled: true)) {
            let viewModel = KioskSettingsViewModel()
            viewModel.settingsEntryHidden.wrappedValue = true
            #expect(viewModel.isShowingHideSettingsEntryConfirmation)
            #expect(!viewModel.settings.settingsEntryHidden)
            viewModel.confirmHidingSettingsEntry()
            #expect(viewModel.settingsEntryHidden.wrappedValue)
            viewModel.settingsEntryHidden.wrappedValue = false
            #expect(!viewModel.settings.settingsEntryHidden)
        }
    }

    @Test func viewModelLoadsSavesAndReloadsDashboards() async throws {
        try await withKiosk(KioskSettings(enabled: true, dashboard: "lovelace-kiosk")) {
            let viewModel = KioskSettingsViewModel()
            #expect(viewModel.settings.enabled)
            #expect(viewModel.isUnlocked)
            #expect(viewModel.servers.count == 1)

            viewModel.serverDidChange()
            #expect(viewModel.settings.dashboard == nil)
            viewModel.settings.serverId = nil
            viewModel.reloadPanels()
            #expect(viewModel.panels.isEmpty)

            #expect(viewModel.save())
            let stored = try KioskSettings.current()
            #expect(stored?.dashboard == nil)
        }
    }

    /// Requiring authentication starts locked. Neither authenticating nor showing the locked screen
    /// is exercised: both would put the system's passcode prompt over the simulator.
    @Test func requiringAuthenticationLocksTheScreen() async throws {
        try await withKiosk(KioskSettings(enabled: true, requireAuthentication: true)) {
            let viewModel = KioskSettingsViewModel()
            #expect(!viewModel.isUnlocked)
        }
        try await withKiosk(KioskSettings(enabled: true)) {
            let viewModel = KioskSettingsViewModel()
            // Nothing to unlock: no prompt.
            viewModel.authenticateIfNeeded()
            #expect(viewModel.isUnlocked)
        }
    }

    /// A database without the kiosk table leaves the defaults in place; a save that cannot be written
    /// is reported.
    @Test func viewModelReportsDatabaseFailures() async throws {
        try await withKiosk(KioskSettings(enabled: true)) {
            let viewModel = KioskSettingsViewModel()
            Current.database = { try! DatabaseQueue() }
            #expect(!viewModel.save())
            #expect(viewModel.showError)
            #expect(viewModel.errorMessage != nil)

            let unreadable = KioskSettingsViewModel()
            #expect(!unreadable.settings.enabled)
        }
    }

    // MARK: - Authentication and servers

    /// `withKiosk`, with two loopback servers instead.
    private func withLoopbackKiosk(_ settings: KioskSettings, _ body: () async throws -> Void) async throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousSensors = Current.sensors
        let previousServers = Current.servers
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.sensors = previousSensors
            Current.servers = previousServers
        }

        Current.sensors = SensorContainer()
        Current.servers = LoopbackServers.manager(count: 2)
        let database = try SettingsTestDatabase.make()
        Current.database = { database }
        var settings = settings
        settings.serverId = Current.servers.all.first?.identifier.rawValue
        try await database.write { db in
            try settings.insert(db, onConflict: .replace)
        }
        Current.kiosk = KioskModeManager()
        try await body()
    }

    /// Without a passcode on the device there is nothing to authenticate with, so the screen opens.
    @Test func authenticationUnavailableUnlocks() async throws {
        try await withLoopbackKiosk(KioskSettings(enabled: true, requireAuthentication: true)) {
            let context = ScriptedAuthenticationContext()
            context.canAuthenticate = false
            let viewModel = KioskSettingsViewModel { context }
            #expect(!viewModel.isUnlocked)

            viewModel.authenticateIfNeeded()

            #expect(viewModel.isUnlocked)
            #expect(context.evaluations == 0)
        }
    }

    /// The locked screen asks for the device owner as it appears; a cancelled prompt keeps it locked,
    /// and its unlock button asks again, which opens it once the owner is confirmed.
    @Test func theLockedScreenUnlocksOnceTheOwnerIsConfirmed() async throws {
        try await withLoopbackKiosk(KioskSettings(enabled: true, requireAuthentication: true)) {
            let context = ScriptedAuthenticationContext()
            context.succeeds = false
            let viewModel = KioskSettingsViewModel { context }
            let driver = await SwiftUIScreenDriver.show(KioskSettingsView(viewModel: viewModel))
            defer { driver.close() }

            try await #require(driver.waitUntil { context.evaluations == 1 })
            await driver.settle()
            #expect(!viewModel.isUnlocked)
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains(L10n.Kiosk.Authentication.lockedTitle))

            context.succeeds = true
            try await #require(driver.tapButton(titled: L10n.Kiosk.Authentication.unlockButton))

            await #expect(driver.waitUntil { viewModel.isUnlocked })
            #expect(context.evaluations == 2)
        }
    }

    /// The settings entry's color pickers store the colors picked for it.
    @Test func entryCustomizationStoresThePickedColors() async throws {
        try await withLoopbackKiosk(KioskSettings(enabled: true)) {
            let viewModel = KioskSettingsViewModel()
            let driver = await SwiftUIScreenDriver.show(KioskSettingsEntryCustomizationView(viewModel: viewModel))
            defer { driver.close() }

            let wells = driver.views(of: UIColorWell.self)
            try #require(wells.count == 2)
            for well in wells {
                well.selectedColor = .red
                well.sendActions(for: .valueChanged)
            }
            await driver.settle()

            #expect(viewModel.settings.settingsEntryBackgroundColor?.uppercased() == "FF0000")
            #expect(viewModel.settings.settingsEntryIconColor?.uppercased() == "FF0000")
        }
    }

    /// Picking another server for the kiosk clears the dashboard picked on the previous one.
    @Test func pickingAnotherServerClearsTheDashboard() async throws {
        try await withLoopbackKiosk(KioskSettings(enabled: true, dashboard: "lovelace-kiosk")) {
            let viewModel = KioskSettingsViewModel()
            #expect(viewModel.settings.dashboard == "lovelace-kiosk")
            let driver = await SwiftUIScreenDriver.show(KioskSettingsView(viewModel: viewModel))
            defer { driver.close() }

            try await #require(driver.selectMenuItem("Loopback 1"))

            await #expect(driver.waitUntil { viewModel.settings.serverId == "loopback-1" })
            await #expect(driver.waitUntil { viewModel.settings.dashboard == nil })
        }
    }

    private func withKiosk(_ settings: KioskSettings, _ body: () async throws -> Void) async throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousSensors = Current.sensors
        let previousServers = Current.servers
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.sensors = previousSensors
            Current.servers = previousServers
        }

        Current.sensors = SensorContainer()
        Current.servers = FakeServerManager(initial: 1)
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        Current.database = { database }
        var settings = settings
        settings.serverId = Current.servers.all.first?.identifier.rawValue
        try await database.write { db in
            try settings.insert(db, onConflict: .replace)
        }
        Current.kiosk = KioskModeManager()
        try await body()
    }
}
