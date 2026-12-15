import Foundation

/// What an area card shows above its name: `display_type`.
public enum LovelaceAreaCardDisplayType: String, Equatable, Sendable {
    /// Nothing: the card is a tile. What the home dashboard uses.
    case compact
    case icon
    /// The area's picture. The frontend's default.
    case picture
    case camera
    case unknown
}
