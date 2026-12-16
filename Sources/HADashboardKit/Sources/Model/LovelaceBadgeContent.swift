import Foundation

/// What a view badge is.
public enum LovelaceBadgeContent: Equatable, Sendable {
    case entity(LovelaceEntityBadge)
    case shortcut(LovelaceShortcutBadge)
    case alert(LovelaceAlertBadge)
    /// A badge type with no native rendering yet. It is left out of the view.
    case unsupported
}
