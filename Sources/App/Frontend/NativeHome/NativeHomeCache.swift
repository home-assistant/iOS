import Foundation
import HAKit
import Shared

/// What the native dashboards of one server were last drawn from, kept on disk so that the next
/// launch can show them at once and bring them up to date when the server answers.
///
/// It holds the server's answers as they came (the registries, the dashboards' configurations)
/// and the states the entities were in. It is a cache: losing it costs a moment of loading.
///
/// It lives in the app group, where the widgets and the other extensions can read it too, in a
/// folder kept out of backups. Reads and writes are coordinated, since more than one process may
/// touch it. A cache written by an earlier build, in the app's own caches, is moved there when it
/// is first read.
struct NativeHomeCache {
    /// The server's answers the home dashboard is generated from, by a name for each.
    var responses: [String: HADashboardValue] = [:]
    /// The configuration of each of the user's dashboards, by the first component of its address.
    var dashboards: [String: HADashboardValue] = [:]
    var entities: [HAEntity] = []

    private static let filePrefix = "native-home-"

    /// The folder in the app group the caches are kept in, made the first time it is asked for.
    static var directory: URL {
        var directory = AppConstants.AppGroupContainer.appendingPathComponent("NativeHome", isDirectory: true)
        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            // A cache is made again from the server: it has no place in a backup.
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? directory.setResourceValues(values)
        }
        return directory
    }

    /// Where earlier builds kept the caches: the app's own, which nothing else can read.
    static var legacyDirectory: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
    }

    static func fileName(serverId: String) -> String {
        "\(filePrefix)\(serverId.replacingOccurrences(of: "/", with: "-")).json"
    }

    private static func url(serverId: String) -> URL {
        directory.appendingPathComponent(fileName(serverId: serverId))
    }

    /// Moves a cache an earlier build wrote into the app group, when there is one and the app
    /// group has none yet.
    private static func moveLegacyCache(serverId: String) {
        guard let legacy = legacyDirectory?.appendingPathComponent(fileName(serverId: serverId)),
              FileManager.default.fileExists(atPath: legacy.path) else {
            return
        }
        let url = url(serverId: serverId)
        if FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: legacy)
        } else {
            coordinate(writingAt: url) { url in
                try? FileManager.default.moveItem(at: legacy, to: url)
            }
        }
    }

    private static func coordinate(readingAt url: URL, _ read: (URL) -> Void) {
        var error: NSError?
        NSFileCoordinator().coordinate(readingItemAt: url, error: &error, byAccessor: read)
        if let error {
            Current.Log.error("Native home: the cache could not be read: \(error)")
        }
    }

    private static func coordinate(
        writingAt url: URL,
        options: NSFileCoordinator.WritingOptions = [],
        _ write: (URL) -> Void
    ) {
        var error: NSError?
        NSFileCoordinator().coordinate(writingItemAt: url, options: options, error: &error, byAccessor: write)
        if let error {
            Current.Log.error("Native home: the cache could not be written: \(error)")
        }
    }

    /// Reads what was saved for a server. `nil` when nothing was, or it cannot be read any more.
    static func load(serverId: String) -> NativeHomeCache? {
        moveLegacyCache(serverId: serverId)
        var data: Data?
        coordinate(readingAt: url(serverId: serverId)) { url in
            data = try? Data(contentsOf: url)
        }
        guard let data, let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        var cache = NativeHomeCache()
        cache.responses = (root["responses"] as? [String: Any] ?? [:]).mapValues(HADashboardValue.init(any:))
        cache.dashboards = (root["dashboards"] as? [String: Any] ?? [:]).mapValues(HADashboardValue.init(any:))
        cache.entities = (root["states"] as? [[String: Any]] ?? []).compactMap { state in
            guard let entityId = state["entity_id"] as? String, let value = state["state"] as? String else {
                return nil
            }
            let changed = Date(timeIntervalSince1970: state["last_changed"] as? Double ?? 0)
            return try? HAEntity(
                entityId: entityId,
                state: value,
                lastChanged: changed,
                lastUpdated: Date(timeIntervalSince1970: state["last_updated"] as? Double ?? 0),
                attributes: state["attributes"] as? [String: Any] ?? [:],
                context: .init(id: entityId, userId: nil, parentId: nil)
            )
        }
        return cache.responses.isEmpty ? nil : cache
    }

    /// Writes the cache for a server, replacing what was there.
    func save(serverId: String) {
        let states: [[String: Any]] = entities.map { entity in
            let attributes = entity.attributes.dictionary
            return [
                "entity_id": entity.entityId,
                "state": entity.state,
                "last_changed": entity.lastChanged.timeIntervalSince1970,
                "last_updated": entity.lastUpdated.timeIntervalSince1970,
                // An attribute that is not plain JSON (a date an integration left as one) would
                // fail the whole file: that entity goes without its attributes instead.
                "attributes": JSONSerialization.isValidJSONObject(attributes) ? attributes : [:],
            ]
        }
        let root: [String: Any] = [
            "responses": responses.mapValues(\.anyValue),
            "dashboards": dashboards.mapValues(\.anyValue),
            "states": states,
        ]
        guard JSONSerialization.isValidJSONObject(root),
              let data = try? JSONSerialization.data(withJSONObject: root) else {
            Current.Log.error("Native home: the cache could not be written")
            return
        }
        Self.coordinate(writingAt: Self.url(serverId: serverId)) { url in
            try? data.write(to: url, options: .atomic)
        }
    }

    /// Removes what was saved for every server but the ones named: those the app no longer has.
    static func removeAll(except serverIds: [String]) {
        let kept = Set(serverIds.map(fileName(serverId:)))
        for folder in [directory, legacyDirectory].compactMap({ $0 }) {
            let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ??
                []
            for file in files
                where file.lastPathComponent.hasPrefix(filePrefix) && !kept.contains(file.lastPathComponent) {
                remove(at: file)
            }
        }
    }

    static func remove(serverId: String) {
        remove(at: url(serverId: serverId))
        if let legacy = legacyDirectory?.appendingPathComponent(fileName(serverId: serverId)) {
            remove(at: legacy)
        }
    }

    private static func remove(at url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return
        }
        coordinate(writingAt: url, options: .forDeleting) { url in
            try? FileManager.default.removeItem(at: url)
        }
    }
}
