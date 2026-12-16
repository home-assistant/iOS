import Foundation

/// Which control a card feature is: its `type`.
///
/// The cases are the feature types that have a model. Every other type is `unknown` with its
/// name; its configuration is in ``LovelaceCardFeature/raw``.
public enum LovelaceCardFeatureKind: Equatable, Sendable {
    case lightBrightness
    case coverOpenClose
    case targetTemperature
    case fanSpeed
    case alarmModes
    case lockCommands
    case toggle
    /// A line of the entity's recent past, for a sensor.
    case trendGraph
    case unknown(String)

    init(type: String) {
        switch type {
        case "light-brightness": self = .lightBrightness
        case "cover-open-close": self = .coverOpenClose
        case "target-temperature": self = .targetTemperature
        case "fan-speed": self = .fanSpeed
        case "alarm-modes": self = .alarmModes
        case "lock-commands": self = .lockCommands
        case "toggle": self = .toggle
        case "trend-graph": self = .trendGraph
        default: self = .unknown(type)
        }
    }
}
