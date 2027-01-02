import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct AppMigrationImporterTests {
    @Test func aDatabaseFromAnOlderVersionGetsWhatItLacks() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("older-\(UUID().uuidString).sqlite")
        defer { try? FileManager.default.removeItem(at: url) }
        let missingTable = GRDBDatabaseTable.watchServerSettings.rawValue
        let olderTable = GRDBDatabaseTable.kioskSettings.rawValue
        let missingColumn = DatabaseTables.KioskSettings.autoReload.rawValue

        let older = try DatabaseQueue(path: url.path)
        DatabaseQueue.setupSchema(database: older)
        try older.write { db in
            try db.drop(table: missingTable)
            try db.alter(table: olderTable) { $0.drop(column: missingColumn) }
            try db.execute(sql: "INSERT INTO \(olderTable) (id, enabled) VALUES ('kept', 1)")
        }
        try older.close()

        let live = try DatabaseQueue()
        try AppMigrationImporter().restoreDatabase(Data(contentsOf: url), into: live)

        let hasTable = try live.read { try $0.tableExists(missingTable) }
        let columns = try live.read { try $0.columns(in: olderTable).map(\.name) }
        let kept = try live.read { try String.fetchAll($0, sql: "SELECT id FROM \(olderTable)") }
        #expect(hasTable)
        #expect(columns.contains(missingColumn))
        #expect(kept == ["kept"])
    }

    @Test func theMacsOwnIdentifierStaysBehind() throws {
        let key = "macDeviceIdentifier"
        let defaults = try #require(UserDefaults(suiteName: AppConstants.AppGroupID))
        let carriedKey = "app-migration-carried"
        let previous = defaults.string(forKey: key)
        defer {
            defaults.set(previous, forKey: key)
            defaults.removeObject(forKey: carriedKey)
        }

        defaults.set("previous-app", forKey: key)
        defaults.set("carried", forKey: carriedKey)
        let payload = try AppMigrationExporter().makePayload(sessionID: UUID(), grantedPermissions: [])
        let exported = try #require(
            PropertyListSerialization.propertyList(from: payload.appGroupDefaults, format: nil) as? [String: Any]
        )
        #expect(exported[key] == nil)
        #expect(exported[carriedKey] as? String == "carried")
    }
}
