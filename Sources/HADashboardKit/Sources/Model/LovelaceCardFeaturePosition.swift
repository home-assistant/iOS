import Foundation

/// Where a card puts its features: `features_position`.
public enum LovelaceCardFeaturePosition: String, Equatable, Sendable {
    /// Under the card's row. The frontend's default.
    case bottom
    /// Beside the name, in the row.
    case inline
    case unknown
}
