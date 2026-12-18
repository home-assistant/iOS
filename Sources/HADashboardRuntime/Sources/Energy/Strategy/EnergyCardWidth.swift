import Foundation

/// How wide a card is in its section: the frontend's `grid_options.columns`.
public enum EnergyCardWidth: Equatable, Sendable {
    /// What the card asks for itself.
    case automatic
    /// The whole width of the section.
    case full
    /// A number of columns of a 12-column grid, three times over in a section that spans three
    /// view columns: 36 is the whole of such a section, 24 two thirds, 12 a third, and 6 half of
    /// a one-column section. Wider than the section is clamped to it.
    case columns(Int)
}
