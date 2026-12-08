import CoreLocation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Clearing the location history, and a history that cannot be read.
///
/// `.sharedState`: the screen observes the global `Current.database`, which the tests swap.
@Suite(.sharedState)
@MainActor
struct LocationHistoryListViewTests {
    @Test func clearingRemovesEveryEntry() async throws {
        let entry = LocationHistoryEntry(
            updateType: .RegionExit,
            location: CLLocation(latitude: 52.37, longitude: 4.89),
            zone: nil,
            accuracyAuthorization: .fullAccuracy,
            payload: "{}"
        )
        try await SettingsTestDatabase.with({ db in try entry.insert(db) }) { database in
            let driver = await SwiftUIScreenDriver.show(LocationHistoryListView())
            defer { driver.close() }

            await #expect(driver.tapBarButton(titled: L10n.ClientEvents.View.clear))
            let remaining = try await database.read { db in try LocationHistoryEntry.fetchCount(db) }
            #expect(remaining == 0)
            await #expect(driver.waitUntil { driver.barButtons.isEmpty })
        }
    }

    @Test func aHistoryThatCannotBeReadShowsAsEmpty() async throws {
        try await SettingsTestDatabase.withoutTables { _ in
            let driver = await SwiftUIScreenDriver.show(LocationHistoryListView())
            defer { driver.close() }

            let labels = await driver.accessibilityLabels()
            #expect(labels.contains(L10n.Settings.LocationHistory.empty))
            #expect(driver.barButtons.isEmpty)
        }
    }
}
