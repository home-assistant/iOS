import Foundation
import HAKit

public protocol EntityComponentIconsProviderProtocol {
    func iconsMap(for serverId: String) -> EntityComponentIconsMap?
    @discardableResult
    func fetch(for server: Server) async -> EntityComponentIconsMap?
}

/// Fetches and caches, per server, the `entity_component` icon map the frontend uses to resolve
/// entity icons (`frontend/get_icons`). Kept in memory only: the resolved default icon is persisted
/// per entity on `HAAppEntity` (so pickers work offline), while this live map lets state-aware
/// surfaces resolve the current icon without persisting volatile state.
final class EntityComponentIconsService: EntityComponentIconsProviderProtocol {
    static var shared: EntityComponentIconsProviderProtocol = EntityComponentIconsService()

    /// Guards `maps` and `requests`, both of which are read/written from concurrent per-server tasks.
    private let lock = NSLock()
    /// [ServerId: EntityComponentIconsMap]
    private var maps: [String: EntityComponentIconsMap] = [:]
    /// In-flight request per server, so a fetch for one server never cancels another's.
    /// The request in flight for each server, which every caller that asks meanwhile waits on.
    private var tasks: [String: Task<EntityComponentIconsMap, Never>] = [:]

    func iconsMap(for serverId: String) -> EntityComponentIconsMap? {
        lock.lock()
        defer { lock.unlock() }
        return maps[serverId]
    }

    @discardableResult
    func fetch(for server: Server) async -> EntityComponentIconsMap? {
        guard server.info.version >= .frontendGetIconsEntityComponent else {
            return nil
        }
        guard let connection = Current.api(for: server)?.connection else {
            Current.Log.error("No API available to fetch entity component icons")
            return nil
        }

        // Callers that overlap share one request. Cancelling the one in flight for a new one, as
        // this used to, left the first caller waiting for an answer that never came: a cancelled
        // request drops its completion without calling it.
        let serverId = server.identifier.rawValue
        let task = sharedTask(for: serverId) {
            await withCheckedContinuation { continuation in
                connection.send(
                    HATypedRequest<EntityComponentIconsResponse>.frontendGetIcons(category: "entity_component"),
                    completion: { result in
                        switch result {
                        case let .success(data):
                            continuation.resume(returning: data.resources)
                        case let .failure(error):
                            Current.Log.error(userInfo: [
                                "Failed to retrieve entity component icons": error.localizedDescription,
                            ])
                            continuation.resume(returning: [:])
                        }
                    }
                )
            }
        }
        let map = await task.value
        finish(task, for: serverId, with: map)
        return map
    }

    private func sharedTask(
        for serverId: String,
        operation: @escaping () async -> EntityComponentIconsMap
    ) -> Task<EntityComponentIconsMap, Never> {
        lock.lock()
        defer { lock.unlock() }
        if let running = tasks[serverId] {
            return running
        }
        // Sent from the main actor, like the app's other requests: sends racing each other from
        // different threads can reach the server with their identifiers out of order.
        let task = Task { @MainActor in await operation() }
        tasks[serverId] = task
        return task
    }

    private func finish(
        _ task: Task<EntityComponentIconsMap, Never>,
        for serverId: String,
        with map: EntityComponentIconsMap
    ) {
        lock.lock()
        defer { lock.unlock() }
        if tasks[serverId] == task {
            tasks[serverId] = nil
        }
        if !map.isEmpty {
            maps[serverId] = map
        }
    }
}
