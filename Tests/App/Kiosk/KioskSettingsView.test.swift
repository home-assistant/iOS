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
            let syncedKeepScreenOn = await LoadTolerantDeadline.waitUntil { cornerSheet.settings.keepScreenOn }
            #expect(syncedKeepScreenOn)

            cornerSheet.settings.removeHeaderAndSidebar = true
            let syncedHeader = await LoadTolerantDeadline.waitUntil {
                settingsWindow.settings.removeHeaderAndSidebar
            }
            #expect(syncedHeader)
            #expect(settingsWindow.settings.keepScreenOn)
            #expect(settingsWindow.settings.removeHeaderAndSidebar)
        }
    }

    @MainActor
    @Test func concurrentEditsInTwoViewModelsMergeWithoutLosingEitherField() async throws {
        try await withKioskAsync(settings: KioskSettings(enabled: false, keepScreenOn: false)) {
            let settingsWindow = KioskSettingsViewModel()
            let cornerSheet = KioskSettingsViewModel()

            // Edit different fields in both view models on the same tick before either queued save runs.
            settingsWindow.settings.keepScreenOn = true
            cornerSheet.settings.removeHeaderAndSidebar = true

            let merged = await LoadTolerantDeadline.waitUntil {
                settingsWindow.settings.keepScreenOn
                    && settingsWindow.settings.removeHeaderAndSidebar
                    && cornerSheet.settings.keepScreenOn
                    && cornerSheet.settings.removeHeaderAndSidebar
            }
            #expect(merged)

            let persisted = try await Current.database().read { db in
                try KioskSettings.fetchOne(db)
            }
            #expect(persisted?.keepScreenOn == true)
            #expect(persisted?.removeHeaderAndSidebar == true)
        }
    }

    @MainActor
    @Test func externalServerAndDashboardChangePreservesDashboard() async throws {
        try await withKioskAsync(
            settings: KioskSettings(enabled: true),
            serverCount: 2
        ) {
            let viewModel = KioskSettingsViewModel()
            let secondServerId = try #require(Current.servers.all.last?.identifier.rawValue)

            try await Current.database().write { db in
                var updated = try KioskSettings.fetchOne(db) ?? KioskSettings()
                updated.serverId = secondServerId
                updated.dashboard = "lovelace-kiosk"
                try updated.insert(db, onConflict: .replace)
            }

            let synced = await LoadTolerantDeadline.waitUntil {
                viewModel.settings.serverId == secondServerId
            }
            #expect(synced)
            #expect(viewModel.settings.dashboard == "lovelace-kiosk")

            // Switching servers through the picker binding still clears the old server's dashboard.
            let firstServerId = try #require(Current.servers.all.first?.identifier.rawValue)
            viewModel.serverSelection.wrappedValue = firstServerId
            #expect(viewModel.settings.serverId == firstServerId)
            #expect(viewModel.settings.dashboard == nil)
        }
    }

    @MainActor
    @Test func externalUpdateDisablingAuthenticationUnlocksLockedViewModel() async throws {
        try await withKioskAsync(settings: KioskSettings(enabled: true, requireAuthentication: true)) {
            let viewModel = KioskSettingsViewModel()
            #expect(!viewModel.isUnlocked)

            try await Current.database().write { db in
                var updated = try KioskSettings.fetchOne(db) ?? KioskSettings()
                updated.requireAuthentication = false
                try updated.insert(db, onConflict: .replace)
            }

            let unlocked = await LoadTolerantDeadline.waitUntil { viewModel.isUnlocked }
            #expect(unlocked)
        }
    }

    @MainActor
    @Test func externalUpdateEnablingAuthenticationRelocksUnauthenticatedViewModel() async throws {
        try await withKioskAsync(settings: KioskSettings(enabled: true, requireAuthentication: false)) {
            let editorWindow = KioskSettingsViewModel()
            let otherWindow = KioskSettingsViewModel()
            #expect(editorWindow.isUnlocked)
            #expect(otherWindow.isUnlocked)

            // Enabling authentication in one window keeps the editing window unlocked while
            // relocking any other open window that has not authenticated yet.
            editorWindow.settings.requireAuthentication = true

            let otherRelocked = await LoadTolerantDeadline.waitUntil { !otherWindow.isUnlocked }
            #expect(otherRelocked)
            #expect(editorWindow.isUnlocked)
        }
    }

    @MainActor
    @Test func concurrentServerSwitchAndDashboardEditKeepsNewServersDashboard() async throws {
        try await withKioskAsync(settings: KioskSettings(enabled: true), serverCount: 2) {
            let firstServerId = try #require(Current.servers.all.first?.identifier.rawValue)
            let secondServerId = try #require(Current.servers.all.last?.identifier.rawValue)

            let serverSwitcher = KioskSettingsViewModel()
            let dashboardEditor = KioskSettingsViewModel()
            #expect(serverSwitcher.settings.serverId == firstServerId)
            #expect(dashboardEditor.settings.serverId == firstServerId)

            // One view switches to server B (with its own dashboard) while the other concurrently
            // edits server A's dashboard before observing the server change.
            try await Current.database().write { db in
                var switched = try KioskSettings.fetchOne(db) ?? KioskSettings()
                switched.serverId = secondServerId
                switched.dashboard = "server-b-dashboard"
                try switched.insert(db, onConflict: .replace)
            }
            dashboardEditor.settings.dashboard = "server-a-dashboard"
            #expect(dashboardEditor.save())

            let persisted = try await Current.database().read { db in
                try KioskSettings.fetchOne(db)
            }
            #expect(persisted?.serverId == secondServerId)
            #expect(persisted?.dashboard == "server-b-dashboard")
            #expect(dashboardEditor.settings.serverId == secondServerId)
            #expect(dashboardEditor.settings.dashboard == "server-b-dashboard")
        }
    }

    @MainActor
    @Test func concurrentUnrelatedEditRelocksAndRejectsWriteWhenAnotherWindowEnablesAuthentication() async throws {
        try await withKioskAsync(settings: KioskSettings(enabled: true, requireAuthentication: false)) {
            let unauthenticatedWindow = KioskSettingsViewModel()
            #expect(unauthenticatedWindow.isUnlocked)

            // Another window enables authentication in GRDB before this window saves an unrelated edit.
            try await Current.database().write { db in
                var updated = try KioskSettings.fetchOne(db) ?? KioskSettings()
                updated.requireAuthentication = true
                try updated.insert(db, onConflict: .replace)
            }

            unauthenticatedWindow.settings.keepScreenOn = true
            let savedConcurrent = unauthenticatedWindow.save()
            #expect(!savedConcurrent)
            #expect(!unauthenticatedWindow.isUnlocked)
            #expect(!unauthenticatedWindow.settings.keepScreenOn)

            // Writes attempted after relocking (e.g. from pushed sub-pages) are also rejected and reverted.
            unauthenticatedWindow.settings.screensaver.enabled = true
            let savedWhileLocked = unauthenticatedWindow.save()
            #expect(!savedWhileLocked)
            #expect(!unauthenticatedWindow.settings.screensaver.enabled)

            let persisted = try await Current.database().read { db in
                try KioskSettings.fetchOne(db)
            }
            #expect(persisted?.requireAuthentication == true)
            #expect(persisted?.keepScreenOn == false)
            #expect(persisted?.screensaver.enabled == false)
        }
    }

    @MainActor
    @Test func selectingDashboardWhenStoredRowHasNoServerIdPersistsDashboard() async throws {
        try await withKioskAsync(
            settings: KioskSettings(enabled: true, serverId: nil, dashboard: nil),
            preserveNilServerId: true
        ) {
            let viewModel = KioskSettingsViewModel()
            let defaultServerId = try #require(Current.servers.all.first?.identifier.rawValue)
            #expect(viewModel.settings.serverId == defaultServerId)

            viewModel.settings.dashboard = "lovelace-home"
            #expect(viewModel.save())

            let persisted = try await Current.database().read { db in
                try KioskSettings.fetchOne(db)
            }
            #expect(persisted?.serverId == defaultServerId)
            #expect(persisted?.dashboard == "lovelace-home")
            #expect(viewModel.settings.dashboard == "lovelace-home")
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
            let sawFirst = await LoadTolerantDeadline.waitUntil { viewModel.settings.keepScreenOn }
            #expect(sawFirst)

            // Write a second external change immediately after: if the first external delivery had
            // queued an async save on the main queue, it would overwrite this newer flag back to false.
            try await Current.database().write { db in
                var newer = try KioskSettings.fetchOne(db) ?? KioskSettings()
                newer.removeHeaderAndSidebar = true
                try newer.insert(db, onConflict: .replace)
            }
            let sawSecond = await LoadTolerantDeadline.waitUntil { viewModel.settings.removeHeaderAndSidebar }
            #expect(sawSecond)
            await LoadTolerantDeadline.mainQueueTurn()

            let persisted = try await Current.database().read { db in
                try KioskSettings.fetchOne(db)
            }
            #expect(persisted?.keepScreenOn == true)
            #expect(persisted?.removeHeaderAndSidebar == true)
        }
    }

    @MainActor
    private func withKioskAsync(
        settings: KioskSettings,
        serverCount: Int = 1,
        preserveNilServerId: Bool = false,
        _ body: () async throws -> Void
    ) async throws {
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
        Current.servers = FakeServerManager(initial: serverCount)
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        Current.database = { database }

        var settings = settings
        if !preserveNilServerId {
            settings.serverId = Current.servers.all.first?.identifier.rawValue
        }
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
