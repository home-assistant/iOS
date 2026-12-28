import Foundation
import GRDB

// `WatchServerSettings` itself lives in the `HAModels` package; these are its
// `Current.database()`-backed queries.
public extension WatchServerSettings {
    /// Posted on the main queue when the watch was sent other settings than it had.
    static let didChangeNotification = Notification.Name("WatchServerSettingsDidChange")

    /// The servers something was changed for. Everything is on for the others, and for all of them when this
    /// can't be read: an error must not take someone's servers off their watch.
    static func all() -> [WatchServerSettings] {
        do {
            return try Current.database().read { db in
                try WatchServerSettings.fetchAll(db)
            }
        } catch {
            Current.Log.error("Failed to read the watch's server settings: \(error.localizedDescription)")
            return []
        }
    }

    /// The servers the watch app is not to use.
    static func hiddenServerIds() -> Set<String> {
        Set(all().filter { !$0.isShown }.map(\.serverId))
    }

    /// The servers the watch app is to have no home dashboard of, the hidden ones included.
    static func serverIdsWithoutHome() -> Set<String> {
        Set(all().filter { !$0.isShown || !$0.showsHome }.map(\.serverId))
    }

    static func settings(forServerId serverId: String) -> WatchServerSettings {
        all().first { $0.serverId == serverId } ?? WatchServerSettings(serverId: serverId)
    }

    func save() throws {
        try Current.database().write { db in
            try insert(db, onConflict: .replace)
        }
    }

    /// Drops the row for a server that no longer exists.
    static func delete(serverId: String) {
        do {
            _ = try Current.database().write { db in
                try WatchServerSettings.deleteOne(db, key: serverId)
            }
        } catch {
            Current.Log.error("Failed to delete the watch's settings for \(serverId): \(error.localizedDescription)")
        }
    }
}
