import HAKit

/// State fields used to build a local entity row after the registry and icons have loaded.
/// The index has no use for event context or timestamps, which are costly to parse for every entity.
public struct AppEntityMetadata: HADataDecodable {
    public let entityId: String
    public let domain: String
    public let friendlyName: String?
    public let icon: String?
    public let deviceClass: String?

    public init(data: HAData) throws {
        let entityId: String = try data.decode("entity_id")
        guard let dot = entityId.firstIndex(of: "."), dot != entityId.startIndex,
              entityId.index(after: dot) != entityId.endIndex else {
            throw HADataError.couldntTransform(key: "entity_id")
        }
        // Require a state even though its value isn't stored.
        let _: String = try data.decode("state")
        let attributes: [String: Any] = try data.decode("attributes")
        self.entityId = entityId
        self.domain = String(entityId[..<dot])
        self.friendlyName = attributes["friendly_name"] as? String
        self.icon = attributes["icon"] as? String
        self.deviceClass = attributes["device_class"] as? String
    }
}
