import Foundation
import GRDB

public extension WatchComplicationConfig {
    func resolvedValuePrecision(_ db: Database) throws -> Int? {
        if let valuePrecision {
            return valuePrecision
        }
        guard let entityId else {
            return nil
        }
        let column = DatabaseTables.DisplayEntityRegistry.self
        return try Int.fetchOne(
            db,
            sql: """
            SELECT \(column.decimalPlaces.rawValue)
            FROM \(GRDBDatabaseTable.displayEntityRegistry.rawValue)
            WHERE \(column.serverId.rawValue) = ? AND \(column.entityId.rawValue) = ?
            """,
            arguments: [serverId, entityId]
        )
    }
}
