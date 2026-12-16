import Foundation
import HADashboardKit

/// The state of one entity, as a strategy reads it: the frontend's `HassEntityState`.
public struct DashboardEntityState: Equatable, Sendable {
    public let entityId: String
    public let state: String
    public let attributes: [String: HADashboardValue]

    public init(entityId: String, state: String, attributes: [String: HADashboardValue] = [:]) {
        self.entityId = entityId
        self.state = state
        self.attributes = attributes
    }

    /// The part of the entity id before the dot: `light` of `light.kitchen`.
    public var domain: String {
        Self.domain(of: entityId)
    }

    public var deviceClass: String? {
        attributes["device_class"]?.stringValue
    }

    /// Whether the entity's `supported_features` has `feature`'s bit set.
    public func supportsFeature(_ feature: Int) -> Bool {
        ((attributes["supported_features"]?.intValue ?? 0) & feature) != 0
    }

    public static func domain(of entityId: String) -> String {
        entityId.split(separator: ".", maxSplits: 1).first.map(String.init) ?? entityId
    }
}
