import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

@Suite(.sharedState)
struct KioskSettingsViewTests {
    @MainActor
    @Test func kioskSettingsScreenShowsCommandConfirmationToggle() throws {
        try withKiosk(settings: KioskSettings(enabled: true, acceptRemoteCommands: true)) {
            assertLightDarkSnapshots(
                of: NavigationView { KioskSettingsView() },
                drawHierarchyInKeyWindow: true
            )
        }
    }

    @MainActor
    @Test func kioskSettingsScreenHidesCommandConfirmationToggleWhenRemoteCommandsAreRefused() throws {
        // Nothing runs remotely, so there is no confirmation to configure: the row goes away with it.
        try withKiosk(settings: KioskSettings(enabled: true, acceptRemoteCommands: false)) {
            assertLightDarkSnapshots(
                of: NavigationView { KioskSettingsView() },
                drawHierarchyInKeyWindow: true
            )
        }
    }

    @available(iOS 18, *)
    @MainActor
    @Test func settingsSearchIndexesTheConfirmationRowWhileItIsShown() throws {
        try withKiosk(settings: KioskSettings(acceptRemoteCommands: true)) {
            let titles = KioskSettingsView.settingsSearchEntries.map(\.title)
            #expect(titles.contains(L10n.Kiosk.CommandConfirmation.title))
        }
    }

    @MainActor
    @Test func settingsSearchSkipsTheConfirmationRowWhileItIsHidden() throws {
        // Search must not advertise Kiosk for a row the screen does not show.
        try withKiosk(settings: KioskSettings(acceptRemoteCommands: false)) {
            let titles = KioskSettingsView.settingsSearchEntries.map(\.title)
            #expect(!titles.contains(L10n.Kiosk.CommandConfirmation.title))
            #expect(titles.contains(L10n.Kiosk.AcceptRemoteCommands.title))
        }
    }

    @MainActor
    @Test func settingsSearchSkipsHideStatusBarOnMac() throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        try withKiosk(settings: KioskSettings(acceptRemoteCommands: true)) {
            let titles = KioskSettingsView.settingsSearchEntries.map(\.title)
            #expect(!titles.contains(L10n.Kiosk.hideStatusBar))
            #expect(titles.contains(L10n.Kiosk.enabled))
            #expect(titles.contains(L10n.Kiosk.keepScreenOn))
            #expect(titles.contains(L10n.Kiosk.AcceptRemoteCommands.title))
        }
    }

    @MainActor
    @Test func twoViewModelsStayInSyncWithoutOverwritingEachOther() async throws {
        try await withKioskAsync(settings: KioskSettings(enabled: false, keepScreenOn: false)) {
            let settingsWindow = KioskSettingsViewModel()
            let cornerSheet = KioskSettingsViewModel()

            settingsWindow.settings.keepScreenOn = true
            for _ in 0 ..< 100 where !cornerSheet.settings.keepScreenOn {
                try await Task.sleep(for: .milliseconds(10))
            }
            #expect(cornerSheet.settings.keepScreenOn)

            cornerSheet.settings.removeHeaderAndSidebar = true
            for _ in 0 ..< 100 where !settingsWindow.settings.removeHeaderAndSidebar {
                try await Task.sleep(for: .milliseconds(10))
            }
            #expect(settingsWindow.settings.keepScreenOn)
            #expect(settingsWindow.settings.removeHeaderAndSidebar)
        }
    }

    @MainActor
    @Test func externalUpdateDoesNotScheduleStaleSaveOverNewerDatabaseState() async throws {
        try await withKioskAsync(settings: KioskSettings(enabled: false, keepScreenOn: false)) {
            let viewModel = KioskSettingsViewModel()

            try await Current.database().write { db in
                var updated = try KioskSettings.fetchOne(db) ?? KioskSettings()
                updated.keepScreenOn = true
                try updated.insert(db, onConflict: .replace)
            }
            for _ in 0 ..< 100 where !viewModel.settings.keepScreenOn {
                try await Task.sleep(for: .milliseconds(10))
            }
            #expect(viewModel.settings.keepScreenOn)

            // Write a second external change immediately after: if the first external delivery had
            // queued an async save on the main queue, it would overwrite this newer flag back to false.
            try await Current.database().write { db in
                var newer = try KioskSettings.fetchOne(db) ?? KioskSettings()
                newer.removeHeaderAndSidebar = true
                try newer.insert(db, onConflict: .replace)
            }
            for _ in 0 ..< 100 where !viewModel.settings.removeHeaderAndSidebar {
                try await Task.sleep(for: .milliseconds(10))
            }
            try await Task.sleep(for: .milliseconds(100))

            let persisted = try await Current.database().read { db in
                try KioskSettings.fetchOne(db)
            }
            #expect(persisted?.keepScreenOn == true)
            #expect(persisted?.removeHeaderAndSidebar == true)
        }
    }

    @MainActor
    private func withKioskAsync(settings: KioskSettings, _ body: () async throws -> Void) async throws {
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

    /// Points `Current` at a fresh in-memory database holding `settings`, so the screen's view model
    /// and the settings search read them instead of whatever the shared test database happens to carry.
    @MainActor
    private func withKiosk(settings: KioskSettings, _ body: () throws -> Void) throws {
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
        try database.write { db in
            try settings.insert(db, onConflict: .replace)
        }
        Current.kiosk = KioskModeManager()

        try body()
    }
}
