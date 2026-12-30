import Foundation
import GRDB
@testable import Shared
import Testing

struct WatchComplicationConfigDisplayPrecisionTests {
    private func database(registry: [EntityRegistryListForDisplay.Entity]) throws -> DatabaseQueue {
        let database = try DatabaseQueue(path: ":memory:")
        try DisplayEntityRegistryTable().createIfNeeded(database: database)
        try database.write { db in
            for entity in registry {
                try entity.insert(db)
            }
        }
        return database
    }

    private func entity(
        serverId: String,
        entityId: String,
        decimalPlaces: Int?
    ) -> EntityRegistryListForDisplay.Entity {
        var entity = EntityRegistryListForDisplay.Entity(entityId: entityId, decimalPlaces: decimalPlaces)
        entity.serverId = serverId
        return entity
    }

    @Test func followsHomeAssistantsPrecisionWhenTheUserSetNone() throws {
        let database = try database(registry: [
            entity(serverId: "server-1", entityId: "sensor.power", decimalPlaces: 0),
            entity(serverId: "server-2", entityId: "sensor.power", decimalPlaces: 3),
        ])
        let config = WatchComplicationConfig(serverId: "server-1", entityId: "sensor.power")
        let precision = try database.read { try config.resolvedValuePrecision($0) }
        #expect(precision == 0)
    }

    @Test func theUsersPrecisionWins() throws {
        let database = try database(registry: [
            entity(serverId: "server-1", entityId: "sensor.power", decimalPlaces: 0),
        ])
        let config = WatchComplicationConfig(serverId: "server-1", entityId: "sensor.power", valuePrecision: 2)
        let precision = try database.read { try config.resolvedValuePrecision($0) }
        #expect(precision == 2)
    }

    @Test func noPrecisionWithoutARegistryValue() throws {
        let database = try database(registry: [
            entity(serverId: "server-1", entityId: "sensor.text", decimalPlaces: nil),
        ])
        let missingRow = WatchComplicationConfig(serverId: "server-1", entityId: "sensor.unknown")
        let nullValue = WatchComplicationConfig(serverId: "server-1", entityId: "sensor.text")
        let template = WatchComplicationConfig(serverId: "server-1", kind: .customTemplate)
        let precisions = try database.read { db in
            try [missingRow, nullValue, template].map { try $0.resolvedValuePrecision(db) }
        }
        #expect(precisions == [nil, nil, nil])
    }
}
