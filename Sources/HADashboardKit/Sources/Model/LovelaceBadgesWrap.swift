import Foundation

/// What a view's badges do when there are more than fit one row. `badges_wrap` in the frontend.
public enum LovelaceBadgesWrap: String, Equatable, Sendable {
    /// They go on to more rows.
    case wrap
    /// They stay on one row, which scrolls sideways.
    case scroll
    case unknown
}
