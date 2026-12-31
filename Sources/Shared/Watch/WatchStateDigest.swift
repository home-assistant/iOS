import Foundation

public struct WatchStateDigest: Equatable {
    public let state: String
    public let lastUpdated: String

    public static let batchSize = 400

    public init(state: String, lastUpdated: String) {
        self.state = state
        self.lastUpdated = lastUpdated
    }

    public static func batches(of entityIds: [String]) -> [[String]] {
        stride(from: 0, to: entityIds.count, by: batchSize).map { start in
            Array(entityIds[start ..< min(start + batchSize, entityIds.count)])
        }
    }

    public static func body(fromStates data: Data, entityIds: Set<String>) -> Data? {
        guard let states = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return nil
        }
        var digests: [String: [String]] = [:]
        for state in states {
            guard let entityId = state["entity_id"] as? String, entityIds.contains(entityId),
                  let value = state["state"] as? String,
                  let lastUpdated = state["last_updated"] as? String else {
                continue
            }
            digests[entityId] = [value, lastUpdated]
        }
        return try? JSONSerialization.data(withJSONObject: digests, options: .sortedKeys)
    }

    public static func digests(from data: Data) -> [String: WatchStateDigest]? {
        guard let values = try? JSONSerialization.jsonObject(with: data) as? [String: [String]] else {
            return nil
        }
        return values.compactMapValues { value in
            value.count == 2 ? WatchStateDigest(state: value[0], lastUpdated: value[1]) : nil
        }
    }
}
