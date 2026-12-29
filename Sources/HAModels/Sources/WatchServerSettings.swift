import Foundation
import GRDB

/// What the Apple Watch app does with one of the iPhone's servers.
///
/// A row exists only once the person has changed something for that server: absent means everything is on.
/// It is not part of `WatchConfig`, which the watch edits and sends back whole: a watch app that doesn't know
/// of a setting would erase it. The iPhone alone writes these, and sends them with the database mirror.
///
/// Pure, extension-safe model (Foundation + GRDB only); the `Current.database()`-backed queries
/// live in an extension in the `Shared` module.
public struct WatchServerSettings: Codable, FetchableRecord, PersistableRecord, Equatable, Identifiable, Sendable {
    public static let databaseTableName = GRDBDatabaseTable.watchServerSettings.rawValue

    /// The server this applies to. One row per server, so the id is the server's own identifier.
    public var serverId: String
    /// Whether the watch app uses the server at all.
    public var isShown: Bool
    /// Whether the watch app has a tab with the server's home dashboard.
    public var showsHome: Bool

    public var id: String { serverId }

    public init(serverId: String, isShown: Bool = true, showsHome: Bool = true) {
        self.serverId = serverId
        self.isShown = isShown
        self.showsHome = showsHome
    }
}
