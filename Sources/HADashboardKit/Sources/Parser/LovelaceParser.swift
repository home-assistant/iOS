import Foundation

/// Reads a Lovelace dashboard configuration into a typed model.
///
/// It reads and nothing else: what the model is for (drawing it, listing it, checking it) is up
/// to whoever asks for it.
///
/// The parser never fails on what is inside a dashboard. An unknown card, badge, action or
/// condition is kept as such with its raw configuration, and a missing field takes the frontend's
/// default. It only throws when the document is not a dashboard at all.
public enum LovelaceParser {
    /// Parses a dashboard written in YAML.
    public static func dashboard(yaml: String) throws -> LovelaceDashboard {
        try dashboard(from: LovelaceValue(yaml: yaml))
    }

    /// Parses a dashboard in JSON, for example the reply to `lovelace/config`.
    public static func dashboard(json: Data) throws -> LovelaceDashboard {
        try dashboard(from: LovelaceValue(json: json))
    }

    /// Parses a dashboard already read into values, for example one a strategy generated.
    public static func dashboard(from value: LovelaceValue) throws -> LovelaceDashboard {
        guard value.objectValue != nil else {
            throw LovelaceParserError.notADashboard
        }
        return LovelaceDashboard(value: value)
    }

    /// Parses one view, for example the one a view strategy generated.
    public static func view(from value: LovelaceValue) -> LovelaceView {
        LovelaceView(value: value, index: 0)
    }

    /// Parses one card.
    public static func card(from value: LovelaceValue) -> LovelaceCard {
        LovelaceCard(value: value, index: 0)
    }

    /// Parses one card written in YAML.
    public static func card(yaml: String) throws -> LovelaceCard {
        try card(from: LovelaceValue(yaml: yaml))
    }
}
