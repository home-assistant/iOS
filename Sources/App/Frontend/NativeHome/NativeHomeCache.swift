import Foundation
import HAKit
import Shared

/// What the native dashboards of one server were last drawn from, kept on disk so that the next
/// launch can show them at once and bring them up to date when the server answers.
///
/// It holds the server's answers as they came (the registries, the dashboards' configurations)
/// and the states the entities were in, written as ``DashboardCacheContents`` writes them. It is
/// a cache: losing it costs a moment of loading.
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
        guard let data, let contents = DashboardCacheContents(data: data) else {
            return nil
        }
        return NativeHomeCache(
            responses: contents.responses,
            dashboards: contents.dashboards,
            entities: contents.entities
        )
    }

    /// Writes the cache for a server, replacing what was there.
    func save(serverId: String) {
        let contents = DashboardCacheContents(responses: responses, dashboards: dashboards, entities: entities)
        guard let data = contents.data() else {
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
