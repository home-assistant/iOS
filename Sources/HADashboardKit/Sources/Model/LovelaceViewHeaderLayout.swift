import Foundation

/// How a view header places its card and badges: the header's `layout`.
public enum LovelaceViewHeaderLayout: String, Equatable, Sendable {
    /// Card and badges at the leading edge.
    case start
    /// Card and badges centered. The frontend's default.
    case center
    /// Centered on a narrow screen; the card leading and the badges trailing on a wide one.
    case responsive
    case unknown
}
