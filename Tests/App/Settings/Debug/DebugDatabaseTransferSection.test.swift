import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Renders the debug transfer section against databases with and without its tables.
/// Shared state: swaps `Current.database`.
@MainActor
@Suite(.sharedState)
struct DebugDatabaseTransferSectionTests {
    private func seedWatchConfig(_ db: Database) throws {
        try WatchConfig(id: WatchConfig.watchConfigId, items: [
            .init(id: "watch-item", serverId: "server", type: .script),
        ]).insert(db)
    }

    /// With rows to export, the availability check enables export; the buttons themselves are
    /// SwiftUI buttons inside one row, which a unit test cannot press.
    @Test func rendersWithExportableContent() async throws {
        try await SettingsTestDatabase.with(seedWatchConfig) { _ in
            let hasContent = try DebugDatabaseTransfer.hasExportableContent(part: .watchConfiguration)
            #expect(hasContent)
            let screen = await RecordingScreen.show(List { DebugDatabaseTransferSection(part: .watchConfiguration) })
            defer { screen.close() }
            await screen.settle()
        }
    }

    /// A database without the tables leaves export unavailable instead of failing the screen.
    @Test func unreadableAvailabilityDisablesExport() async throws {
        try await SettingsTestDatabase.with { _ in
            Current.database = { try! DatabaseQueue() }
            let screen = await RecordingScreen.show(List { DebugDatabaseTransferSection(part: .customWidgets) })
            defer { screen.close() }
            await screen.settle()
            #expect(screen.presented(UIActivityViewController.self).isEmpty)
        }
    }

    // MARK: - Exporting and importing

    private static let carPlayItem = MagicItem(id: "carplay-script", serverId: "server", type: .script)

    private func seedCarPlay(_ db: Database) throws {
        try CarPlayConfig(quickAccessItems: [Self.carPlayItem]).insert(db)
    }

    /// Exports the CarPlay configuration of a database of its own and returns the file.
    private func carPlayExport() async throws -> URL {
        try await SettingsTestDatabase.with(seedCarPlay) { _ in
            try DebugDatabaseTransfer.exportURL(part: .carPlayConfiguration)
        }
    }

    private func show(
        _ part: DebugDatabaseTransfer.Part,
        onImportComplete: @escaping () -> Void = {}
    ) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(List {
            DebugDatabaseTransferSection(part: part, onImportComplete: onImportComplete)
        })
    }

    /// Picks `urls` in the file importer the import button opens.
    private func pick(_ urls: [URL], in driver: SwiftUIScreenDriver) async throws {
        await driver.tapButton(titled: L10n.Settings.Debugging.DatabaseTransfer.Import.title)
        try await #require(driver.waitUntil { driver.presented is UIDocumentPickerViewController })
        let picker = try #require(driver.presented as? UIDocumentPickerViewController)
        let delegate = try #require(picker.delegate)
        // The picker is gone by the time it reports what was picked, as when a person picks a file.
        await driver.dismissPresented()
        delegate.documentPicker?(picker, didPickDocumentsAt: urls)
        await driver.settle()
    }

    @Test func exportingSharesTheExportedFile() async throws {
        try await SettingsTestDatabase.with(seedCarPlay) { _ in
            let driver = await show(.carPlayConfiguration)
            defer { driver.close() }
            await driver.tapButton(titled: L10n.Settings.Debugging.DatabaseTransfer.Export.title)

            await #expect(driver.waitUntil { driver.presented is UIActivityViewController })
            await driver.dismissPresented()
        }
    }

    /// An export that cannot read its tables shows the error instead of a share sheet.
    @Test func aFailedExportShowsTheError() async throws {
        try await SettingsTestDatabase.with(seedCarPlay) { _ in
            let driver = await show(.carPlayConfiguration)
            defer { driver.close() }
            try await SettingsTestDatabase.closed {
                await driver.tapButton(titled: L10n.Settings.Debugging.DatabaseTransfer.Export.title)
                try await #require(driver.waitUntil { driver.alert != nil })
            }
            #expect(driver.alert?.title == L10n.errorLabel)
            #expect(driver.alert?.message?.isEmpty == false)
            await driver.tapAlertButton(L10n.okLabel)
        }
    }

    /// Picking an export of the same feature asks for confirmation, and confirming replaces the
    /// feature's records with the file's, runs the post-import cleanup and tells the screen.
    @Test func confirmingAnImportReplacesTheFeatureRecords() async throws {
        let file = try await carPlayExport()
        defer { try? FileManager.default.removeItem(at: file) }
        let previousModelManager = Current.modelManager
        let previousServers = Current.servers
        let modelManager = CountingLegacyModelManager()
        Current.modelManager = modelManager
        Current.servers = FakeServerManager(initial: 0)
        defer {
            Current.modelManager = previousModelManager
            Current.servers = previousServers
        }

        try await SettingsTestDatabase.with { database in
            var completions = 0
            let driver = await show(.carPlayConfiguration) { completions += 1 }
            defer { driver.close() }
            try await pick([file], in: driver)
            try await #require(driver.waitUntil { driver.alert != nil })
            #expect(driver.alert?.title == L10n.Settings.Debugging.DatabaseTransfer.Import.Confirmation.title(
                DebugDatabaseTransfer.Part.carPlayConfiguration.title
            ))
            await driver.tapAlertButton(L10n.Settings.Debugging.DatabaseTransfer.Import.Confirmation.button)

            await #expect(driver.waitUntil { completions == 1 })
            #expect(modelManager.cleanupCallCount == 1)
            let configs = try await database.read { db in try CarPlayConfig.fetchCount(db) }
            #expect(configs == 1)
        }
    }

    /// Cancelling the confirmation leaves the database alone.
    @Test func cancellingAnImportKeepsTheRecords() async throws {
        let file = try await carPlayExport()
        defer { try? FileManager.default.removeItem(at: file) }

        try await SettingsTestDatabase.with { database in
            var completions = 0
            let driver = await show(.carPlayConfiguration) { completions += 1 }
            defer { driver.close() }
            try await pick([file], in: driver)
            try await #require(driver.waitUntil { driver.alert != nil })
            await driver.tapAlertButton(L10n.cancelLabel)

            #expect(completions == 0)
            let configs = try await database.read { db in try CarPlayConfig.fetchCount(db) }
            #expect(configs == 0)
        }
    }

    /// A file gone by the time the import is confirmed fails the import with its error.
    @Test func anImportThatCannotReadItsFileShowsTheError() async throws {
        let file = try await carPlayExport()
        defer { try? FileManager.default.removeItem(at: file) }

        try await SettingsTestDatabase.with { _ in
            var completions = 0
            let driver = await show(.carPlayConfiguration) { completions += 1 }
            defer { driver.close() }
            try await pick([file], in: driver)
            try await #require(driver.waitUntil { driver.alert != nil })
            try FileManager.default.removeItem(at: file)
            // The error replaces the confirmation as soon as the import fails.
            let confirm = try #require(driver.alert?.actions.first {
                $0.title == L10n.Settings.Debugging.DatabaseTransfer.Import.Confirmation.button
            })
            confirm.ha_handler(confirm)
            driver.host.dismiss(animated: false)

            try await #require(driver.waitUntil { driver.alert?.title == L10n.errorLabel })
            #expect(completions == 0)
            await driver.tapAlertButton(L10n.okLabel)
        }
    }

    /// An export of another feature is turned down before anything is asked.
    @Test func pickingAnotherFeaturesExportShowsTheError() async throws {
        let file = try await carPlayExport()
        defer { try? FileManager.default.removeItem(at: file) }

        try await SettingsTestDatabase.with { _ in
            let driver = await show(.watchConfiguration)
            defer { driver.close() }
            try await pick([file], in: driver)

            try await #require(driver.waitUntil { driver.alert != nil })
            #expect(driver.alert?.message == L10n.Settings.Debugging.DatabaseTransfer.Error.wrongFeatureFile(
                DebugDatabaseTransfer.Part.carPlayConfiguration.title,
                DebugDatabaseTransfer.Part.watchConfiguration.title
            ))
            await driver.tapAlertButton(L10n.okLabel)
        }
    }

    /// A picker that returns no file changes nothing.
    @Test func pickingNoFileAsksNothing() async throws {
        try await SettingsTestDatabase.with { _ in
            let driver = await show(.carPlayConfiguration)
            defer { driver.close() }
            try await pick([], in: driver)
            await driver.settle()
            #expect(driver.alert == nil)
        }
    }
}
