import Foundation

/// One value of a dashboard configuration, in the shape YAML and JSON share.
///
/// A dashboard reaches the app as YAML text (a file the user wrote), as JSON (the `lovelace/config`
/// WebSocket reply) or as the output of a strategy. All three become this tree first, so the typed
/// model is parsed from one representation whatever the source was.
public enum LovelaceValue: Equatable, Sendable {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([LovelaceValue])
    case object([String: LovelaceValue])
}
