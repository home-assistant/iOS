import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing

/// What is left of the watch's configuration after an update to the version without "Hide areas".
@Suite(.isolatedEnvironment)
struct WatchConfigUpgradeTests {
    private static let item = MagicItem(id: "light.kitchen", serverId: "home", type: .entity)
    /// Added by the person, and not one of the areas that were there by themselves.
    private static let area = MagicItem(id: "kitchen", serverId: "home", type: .area)

    /// The table as 2026.12 makes it, with a configuration in it.
    private func shippedDatabase() throws -> DatabaseQueue {
        let database = try DatabaseQueue()
        let encoder = JSONEncoder()
        let assist = try encoder.encode(WatchConfig.Assist(showAssist: false, serverId: "home", pipelineId: "p"))
        let items = try encoder.encode([Self.item, Self.area])
        try database.write { db in
            try db.execute(sql: """
            CREATE TABLE watchConfig (
                id TEXT PRIMARY KEY NOT NULL, assist JSONTEXT NOT NULL, items JSONTEXT NOT NULL,
                layout TEXT, hideAreas BOOLEAN, lastModified DOUBLE
            )
            """)
            try db.execute(
                sql: "INSERT INTO watchConfig VALUES (?, ?, ?, 'grid', 1, 42)",
                arguments: [
                    WatchConfig.watchConfigId,
                    String(decoding: assist, as: UTF8.self),
                    String(decoding: items, as: UTF8.self),
                ]
            )
        }
        return database
    }

    private func check(_ config: WatchConfig?) throws {
        let config = try #require(config)
        #expect(config.id == WatchConfig.watchConfigId)
        #expect(config.items == [Self.item, Self.area])
        #expect(config.layout == .grid)
        #expect(config.assist == .init(showAssist: false, serverId: "home", pipelineId: "p"))
        #expect(config.lastModified == 42)
    }

    @Test func onlyTheColumnGoes() throws {
        let database = try shippedDatabase()
        Current.database = { database }
        try WatchConfigTable().createIfNeeded(database: database)
        let columns = try database.read { db in try db.columns(in: "watchConfig").map(\.name) }
        #expect(Set(columns) == ["id", "assist", "items", "layout", "lastModified"])
        try check(WatchConfig.config())

        // The next launch, and an edit.
        try WatchConfigTable().createIfNeeded(database: database)
        let before = try WatchConfig.config()
        var edited = try #require(before)
        edited.layout = .list
        try database.write { db in try edited.insert(db, onConflict: .replace) }
        let stored = try WatchConfig.config()
        #expect(stored?.layout == .list)
        #expect(stored?.items == [Self.item, Self.area])
    }

    /// An extension may run after the update and before the app, which is what changes the tables.
    @Test func theOldTableCanStillBeUsed() throws {
        let database = try shippedDatabase()
        Current.database = { database }
        try check(WatchConfig.config())
        let before = try WatchConfig.config()
        let config = try #require(before)
        try database.write { db in try config.insert(db, onConflict: .replace) }
        try check(WatchConfig.config())
    }

    /// From a watch or an iPhone that is not updated yet, and from a configuration exported before.
    @Test func theSettingIsPassedOverWhereItIsStillSent() throws {
        let new = try WatchConfig(
            id: WatchConfig.watchConfigId,
            assist: .init(showAssist: false, serverId: "home", pipelineId: "p"),
            items: [Self.item, Self.area],
            layout: .grid,
            lastModified: 42
        ).encodeForWatch()
        var plist = try #require(
            PropertyListSerialization.propertyList(from: new, format: nil) as? [String: Any]
        )
        plist["hideAreas"] = true
        let old = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
        try check(WatchConfig.decodeForWatch(old))
    }
}
