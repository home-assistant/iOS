import Foundation
import HAKit

/// What the dashboards of one server were last drawn from, as it is kept for the next launch: the
/// server's answers as they came (the registries, the dashboards' configurations) and the states
/// the entities were in.
///
/// This is the file's contents, which whatever draws the dashboards reads the same way. Where the
/// file is kept, and how more than one process shares it, is the host's.
public struct DashboardCacheContents {
    /// The server's answers the home dashboard is generated from, by a name for each
    /// (``DashboardServerData/Key``).
    public var responses: [String: HADashboardValue]
    /// The configuration of each of the user's dashboards, by the first component of its address.
    public var dashboards: [String: HADashboardValue]
    public var entities: [HAEntity]

    public init(
        responses: [String: HADashboardValue] = [:],
        dashboards: [String: HADashboardValue] = [:],
        entities: [HAEntity] = []
    ) {
        self.responses = responses
        self.dashboards = dashboards
        self.entities = entities
    }

    /// Reads a file written by ``data()``. `nil` when it is not one, or holds no answers.
    public init?(data: Data) {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        let responses = (root[Field.responses.rawValue] as? [String: Any] ?? [:]).mapValues(HADashboardValue.init(any:))
        guard !responses.isEmpty else {
            return nil
        }
        self.responses = responses
        self.dashboards = (root[Field.dashboards.rawValue] as? [String: Any] ?? [:])
            .mapValues(HADashboardValue.init(any:))
        self.entities = (root[Field.states.rawValue] as? [[String: Any]] ?? []).compactMap { state in
            guard let entityId = state[StateField.entityId.rawValue] as? String,
                  let value = state[StateField.state.rawValue] as? String else {
                return nil
            }
            return try? HAEntity(
                entityId: entityId,
                state: value,
                lastChanged: Date(timeIntervalSince1970: state[StateField.lastChanged.rawValue] as? Double ?? 0),
                lastUpdated: Date(timeIntervalSince1970: state[StateField.lastUpdated.rawValue] as? Double ?? 0),
                attributes: state[StateField.attributes.rawValue] as? [String: Any] ?? [:],
                context: .init(id: entityId, userId: nil, parentId: nil)
            )
        }
    }

    /// The file's contents. `nil` when they cannot be written as JSON.
    public func data() -> Data? {
        let states: [[String: Any]] = entities.map { entity in
            let attributes = entity.attributes.dictionary
            return [
                StateField.entityId.rawValue: entity.entityId,
                StateField.state.rawValue: entity.state,
                StateField.lastChanged.rawValue: entity.lastChanged.timeIntervalSince1970,
                StateField.lastUpdated.rawValue: entity.lastUpdated.timeIntervalSince1970,
                // An attribute that is not plain JSON (a date an integration left as one) would
                // fail the whole file: that entity goes without its attributes instead.
                StateField.attributes.rawValue: JSONSerialization.isValidJSONObject(attributes) ? attributes : [:],
            ]
        }
        let root: [String: Any] = [
            Field.responses.rawValue: responses.mapValues(\.anyValue),
            Field.dashboards.rawValue: dashboards.mapValues(\.anyValue),
            Field.states.rawValue: states,
        ]
        guard JSONSerialization.isValidJSONObject(root) else {
            return nil
        }
        return try? JSONSerialization.data(withJSONObject: root)
    }

    /// The file's top-level fields.
    private enum Field: String {
        case responses
        case dashboards
        case states
    }

    /// The fields of a saved state, as the server names them.
    private enum StateField: String {
        case entityId = "entity_id"
        case state
        case lastChanged = "last_changed"
        case lastUpdated = "last_updated"
        case attributes
    }
}
