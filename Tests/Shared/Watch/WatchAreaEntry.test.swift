import GRDB
@testable import Shared
import SharedTesting
import Testing

/// Coverage for the area entries the watch configuration can hold: which areas may be added, and
/// how a `.area` magic item resolves its name and icon.
@Suite(.sharedState)
struct WatchAreaEntryTests {
    @Test("Only areas holding a watch-compatible entity are addable")
    func dropsAreasWithoutWatchCompatibleEntities() throws {
        try withDatabase { database in
            try database.write { db in
                // A light: a domain the watch can both add and render.
                try Self.entity(entityId: "light.living_room", domain: "light").insert(db)
                // A calendar: the watch has no row for it, so its area must not be offered.
                try Self.entity(entityId: "calendar.garage", domain: "calendar").insert(db)
                // A diagnostic entity is filtered out even though its domain is addable.
                try Self.entity(entityId: "sensor.uptime", domain: "sensor", entityCategory: 1).insert(db)
                // A hidden entity is filtered out even though its domain is addable.
                try Self.entity(entityId: "light.hidden", domain: "light", isHidden: true).insert(db)
                // Rows written before the hidden/category columns shipped carry neither flag. The
                // registry still knows, and is what the filter has to believe — otherwise a server
                // whose entities haven't been rewritten keeps offering entities the user hid.
                try Self.entity(entityId: "light.stale_hidden", domain: "light").insert(db)
                try Self.entity(entityId: "sensor.stale_diagnostic", domain: "sensor").insert(db)
                try EntityRegistryListForDisplay.Entity(
                    serverId: "1",
                    entityId: "light.stale_hidden",
                    hidden: true
                ).insert(db)
                try EntityRegistryListForDisplay.Entity(
                    serverId: "1",
                    entityId: "sensor.stale_diagnostic",
                    entityCategory: 1
                ).insert(db)

                try Self.area(areaId: "living_room", entities: ["light.living_room"]).insert(db)
                try Self.area(areaId: "garage", entities: ["calendar.garage"]).insert(db)
                try Self.area(areaId: "attic", entities: ["sensor.uptime"]).insert(db)
                try Self.area(areaId: "basement", entities: ["light.hidden"]).insert(db)
                try Self.area(areaId: "cellar", entities: ["light.stale_hidden"]).insert(db)
                try Self.area(areaId: "loft", entities: ["sensor.stale_diagnostic"]).insert(db)
                try Self.area(areaId: "empty", entities: []).insert(db)
                // Same entity id on another server: scoping must keep that area out of server 1's list.
                try Self.area(areaId: "office", serverId: "2", entities: ["light.living_room"]).insert(db)
            }

            let addableAreas = try AppArea.fetchWatchPopulatedAreas(for: "1")
            #expect(addableAreas.map(\.areaId) == ["living_room"])
        }
    }

    /// Area entries reference an area, not an entity, so their info comes from the areas table.
    @Test("An area item resolves its name and icon from the areas table")
    func areaItemInfoComesFromTheAreasTable() throws {
        try withDatabase { database in
            try database.write { db in
                try Self.area(
                    areaId: "living_room",
                    icon: "mdi:sofa",
                    entities: ["light.living_room"]
                ).insert(db)
            }

            let provider = MagicItemProvider()
            let info = provider.getInfo(for: .init(id: "living_room", serverId: "1", type: .area))
            #expect(info?.id == "1-living_room")
            #expect(info?.name == "Living Room")
            #expect(info?.iconName == "mdi:sofa")

            // An area the database doesn't know resolves to nothing, like a missing entity does…
            #expect(provider.getInfo(for: .init(id: "garage", serverId: "1", type: .area)) == nil)
            // …and another server's areas are never borrowed.
            #expect(provider.getInfo(for: .init(id: "living_room", serverId: "2", type: .area)) == nil)
        }
    }

    private static func entity(
        entityId: String,
        domain: String,
        serverId: String = "1",
        entityCategory: Int? = nil,
        isHidden: Bool? = nil
    ) -> HAAppEntity {
        .init(
            id: "\(serverId)-\(entityId)",
            entityId: entityId,
            serverId: serverId,
            domain: domain,
            name: entityId,
            icon: nil,
            rawDeviceClass: nil,
            entityCategory: entityCategory,
            isHidden: isHidden
        )
    }

    private static func area(
        areaId: String,
        serverId: String = "1",
        icon: String? = nil,
        entities: Set<String>
    ) -> AppArea {
        .init(
            id: "\(serverId)-\(areaId)",
            serverId: serverId,
            areaId: areaId,
            name: areaId.split(separator: "_").map(\.capitalized).joined(separator: " "),
            aliases: [],
            picture: nil,
            icon: icon,
            sortOrder: nil,
            entities: entities
        )
    }

    private func withDatabase(perform work: (DatabaseQueue) throws -> Void) throws {
        let previousDatabase = Current.database
        let database = try DatabaseQueue(path: ":memory:")
        try AppAreaTable().createIfNeeded(database: database)
        try HAppEntityTable().createIfNeeded(database: database)
        try DisplayEntityRegistryTable().createIfNeeded(database: database)
        Current.database = { database }
        defer { Current.database = previousDatabase }

        try work(database)
    }
}
