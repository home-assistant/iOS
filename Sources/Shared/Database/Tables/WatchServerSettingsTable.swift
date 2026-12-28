import Foundation
import GRDB

final class WatchServerSettingsTable: DatabaseTableProtocol {
    var tableName: String { GRDBDatabaseTable.watchServerSettings.rawValue }
    var definedColumns: [String] { DatabaseTables.WatchServerSettings.allCases.map(\.rawValue) }

    func createIfNeeded(database: DatabaseQueue) throws {
        let shouldCreateTable = try database.read { db in
            try !db.tableExists(tableName)
        }
        if shouldCreateTable {
            try database.write { db in
                try db.create(table: tableName) { t in
                    t.primaryKey(DatabaseTables.WatchServerSettings.serverId.rawValue, .text).notNull()
                    t.column(DatabaseTables.WatchServerSettings.isShown.rawValue, .boolean).notNull()
                    t.column(DatabaseTables.WatchServerSettings.showsHome.rawValue, .boolean).notNull()
                }
            }
        } else {
            try migrateColumns(database: database)
        }
    }
}
