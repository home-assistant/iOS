import Foundation

/// What a heading badge is.
public enum LovelaceHeadingBadgeContent: Equatable, Sendable {
    case button(LovelaceHeadingButtonBadge)
    case entity(LovelaceHeadingEntityBadge)
    /// A badge type with no model, or one whose configuration is missing what it cannot do
    /// without. Its type and configuration are in ``LovelaceHeadingBadge/type`` and
    /// ``LovelaceHeadingBadge/raw``.
    case unknown
}
