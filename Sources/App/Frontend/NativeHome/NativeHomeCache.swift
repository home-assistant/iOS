import Foundation
import HAKit
import Shared

/// What the native dashboards of one server were last drawn from, kept on disk so that the next
/// launch can show them at once and bring them up to date when the server answers.
///
/// It holds the server's answers as they came (the registries, the dashboards' configurations)
/// and the states the entities were in. It is a cache: losing it costs a moment of loading.
struct NativeHomeCache {
    /// The server's answers the home dashboard is generated from, by a name for each.
    var responses: [String: HADashboardValue] = [:]
    /// The configuration of each of the user's dashboards, by the first component of its address.
    var dashboards: [String: HADashboardValue] = [:]
    var entities: [HAEntity] = []

    private static let filePrefix = "native-home-"

    private static func url(serverId: String) -> URL? {
        let name = "\(filePrefix)\(serverId.replacingOccurrences(of: "/", with: "-")).json"
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent(name)
    }

    /// Reads what was saved for a server. `nil` when nothing was, or it cannot be read any more.
    static func load(serverId: String) -> NativeHomeCache? {
        guard let url = url(serverId: serverId), let data = try? Data(contentsOf: url),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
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
        guard let url = Self.url(serverId: serverId) else {
            return
        }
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
        try? data.write(to: url, options: .atomic)
    }

    /// Removes what was saved for every server but the ones named: those the app no longer has.
    static func removeAll(except serverIds: [String]) {
        guard let directory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first,
              let files = try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else {
            return
        }
        let kept = Set(serverIds.compactMap { url(serverId: $0)?.lastPathComponent })
        for file in files where file.lastPathComponent.hasPrefix(filePrefix) && !kept.contains(file.lastPathComponent) {
            try? FileManager.default.removeItem(at: file)
        }
    }

    static func remove(serverId: String) {
        if let url = url(serverId: serverId) {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
