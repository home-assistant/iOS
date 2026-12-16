import Foundation

/// What a view badge is.
public enum LovelaceBadgeContent: Equatable, Sendable {
    case entity(LovelaceEntityBadge)
    case shortcut(LovelaceShortcutBadge)
    case alert(LovelaceAlertBadge)
    /// A badge type with no model, or one whose configuration is missing what it cannot do
    /// without. Its type and configuration are in ``LovelaceBadge/type`` and ``LovelaceBadge/raw``.
    case unknown
}
