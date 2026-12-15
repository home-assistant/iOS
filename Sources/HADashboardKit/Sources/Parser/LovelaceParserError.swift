import Foundation

/// Why a dashboard configuration could not be read at all.
///
/// A card the parser does not know is not an error: it is kept as an unsupported card, so one new
/// card type never costs the user the rest of their dashboard.
public enum LovelaceParserError: Error, Equatable {
    /// The text is not valid YAML. The message is the YAML loader's.
    case invalidYAML(String)
    /// The data is not valid JSON. The message is the JSON reader's.
    case invalidJSON(String)
    /// The document is valid but is not a dashboard: its top level is not a mapping.
    case notADashboard
}
