@testable import HomeAssistant
import SFSafeSymbols
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

struct RemindersSyncSettingsViewTests {
    /// Tall enough that every section, including the completed-items toggle at the bottom, is in
    /// the frame. Reminders access is reported as granted and the settings are the defaults, so the
    /// screen doesn't depend on the test host's EventKit permission or saved defaults.
    @MainActor
    @Test func testSettingsView() async throws {
        let viewModel = RemindersSyncSettingsViewModel(
            authorizationState: { .authorized },
            settings: { RemindersSyncSettings() }
        )
        assertLightDarkSnapshots(
            of: NavigationView { RemindersSyncSettingsView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: 390, height: 1500)
        )
    }

    /// The synced pairings, each with its direction and when it last synced, and the sync button
    /// they bring. `.sharedState`: the screen reads its pairings from `Current.database` when it
    /// appears, and the clock from `Current.date`.
    @MainActor
    @Test(.sharedState) func testSettingsViewWithPairings() async throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let previousDate = Current.date
        Current.date = { now }
        defer { Current.date = previousDate }

        try await SettingsTestDatabase.with({ db in
            for (index, direction) in RemindersSyncDirection.allCases.enumerated() {
                try RemindersSyncConfig(
                    id: "config-\(index)",
                    serverId: "server",
                    todoEntityId: "todo.list\(index)",
                    todoEntityName: "Shopping \(index)",
                    reminderListId: "list-\(index)",
                    reminderListName: "Groceries \(index)",
                    direction: direction,
                    lastSyncDate: index == 0 ? nil : now.addingTimeInterval(-3600 * Double(index))
                ).insert(db)
            }
        }) { _ in
            let viewModel = RemindersSyncSettingsViewModel(
                authorizationState: { .authorized },
                settings: { RemindersSyncSettings() }
            )
            assertLightDarkSnapshots(
                of: NavigationView { RemindersSyncSettingsView(viewModel: viewModel) },
                drawHierarchyInKeyWindow: true,
                layout: .fixed(width: 390, height: 900)
            )
            #expect(viewModel.configs.count == RemindersSyncDirection.allCases.count)
        }
    }

    /// Without Reminders access the screen only explains how to grant it.
    @MainActor
    @Test func testAccessDenied() {
        let viewModel = RemindersSyncSettingsViewModel(
            authorizationState: { .denied },
            settings: { RemindersSyncSettings() }
        )
        viewModel.authorizationState = .denied
        assertLightDarkSnapshots(
            of: NavigationView { RemindersSyncSettingsView(viewModel: viewModel) },
            layout: .fixed(width: 390, height: 600)
        )
    }

    @Test func everyDirectionHasATitleAndAnArrow() {
        let titles = RemindersSyncDirection.allCases.map(\.localizedTitle)
        #expect(titles == [
            L10n.RemindersSync.Direction.bothWays,
            L10n.RemindersSync.Direction.toHomeAssistant,
            L10n.RemindersSync.Direction.toReminders,
        ])
        #expect(RemindersSyncDirection.allCases.map(\.symbol) == [.arrowLeftArrowRight, .arrowRight, .arrowLeft])
    }

    /// The new toggle is reachable from settings search.
    @Test func searchIndexesTheCompletedItemsToggle() {
        let titles = RemindersSyncSettingsView.settingsSearchEntries.map(\.title)
        #expect(titles.contains(L10n.RemindersSync.Settings.Completed.title))
    }
}
