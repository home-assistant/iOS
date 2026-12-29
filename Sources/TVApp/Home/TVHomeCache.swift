import Foundation
import Shared

/// What a server's dashboards were last drawn from, so that the next launch shows them at once.
///
/// tvOS may clear an app's caches when it needs the room, which costs a moment of loading.
enum TVHomeCache {
    /// Saves and removals are carried out in the order they are asked for: a home that is saved as the user
    /// signs out is still gone afterwards, and the last one saved is the one that stays.
    private static let queue = DispatchQueue(label: "io.home-assistant.tv.home-cache", qos: .utility)

    private static func url(serverId: String) -> URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent("home-\(serverId).json")
    }

    static func load(serverId: String) async -> DashboardCacheContents? {
        await withCheckedContinuation { continuation in
            queue.async(qos: .userInitiated) {
                let data = url(serverId: serverId).flatMap { try? Data(contentsOf: $0) }
                continuation.resume(returning: data.flatMap(DashboardCacheContents.init(data:)))
            }
        }
    }

    static func save(_ contents: DashboardCacheContents, serverId: String) {
        queue.async {
            guard let url = url(serverId: serverId), let data = contents.data() else {
                return
            }
            do {
                try data.write(to: url, options: .atomic)
            } catch {
                Current.Log.error("The home could not be saved for the next launch: \(error)")
            }
        }
    }

    static func remove(serverId: String) {
        queue.async {
            url(serverId: serverId).map { try? FileManager.default.removeItem(at: $0) }
        }
    }
}
