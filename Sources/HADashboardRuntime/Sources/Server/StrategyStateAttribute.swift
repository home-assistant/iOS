import Foundation

/// The attributes of a state the dashboard strategies read. The rest stays out of the snapshot
/// they are handed, which is rebuilt from every entity of the server.
public enum StrategyStateAttribute: String, CaseIterable {
    case deviceClass = "device_class"
    case supportedFeatures = "supported_features"
    case supportedColorModes = "supported_color_modes"
    /// The members of a group.
    case entityId = "entity_id"
}
