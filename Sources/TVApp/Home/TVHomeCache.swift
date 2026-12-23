import Foundation
import Shared

/// What a server's dashboards were last drawn from, so that the next launch shows them at once.
///
/// tvOS may clear an app's caches when it needs the room, which costs a moment of loading.
enum TVHomeCache {
    private static func url(serverId: String) -> URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent("home-\(serverId).json")
    }

    static func load(serverId: String) -> DashboardCacheContents? {
        url(serverId: serverId).flatMap { try? Data(contentsOf: $0) }.flatMap(DashboardCacheContents.init(data:))
    }

    static func save(_ contents: DashboardCacheContents, serverId: String) {
        guard let url = url(serverId: serverId), let data = contents.data() else {
            return
        }
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            Current.Log.error("The home could not be saved for the next launch: \(error)")
        }
    }

    static func remove(serverId: String) {
        url(serverId: serverId).map { try? FileManager.default.removeItem(at: $0) }
    }
}
