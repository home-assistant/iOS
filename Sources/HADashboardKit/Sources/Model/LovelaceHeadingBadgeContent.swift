import Foundation

/// What a heading badge is.
public enum LovelaceHeadingBadgeContent: Equatable, Sendable {
    case button(LovelaceHeadingButtonBadge)
    case entity(LovelaceHeadingEntityBadge)
    /// A badge type with no native rendering yet. It is left out of the heading.
    case unsupported
}
