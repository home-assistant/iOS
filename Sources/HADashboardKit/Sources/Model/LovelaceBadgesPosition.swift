import Foundation

/// Where a view header puts the view's badges relative to its card: the header's `badges_position`.
public enum LovelaceBadgesPosition: String, Equatable, Sendable {
    case top
    case bottom
    case unknown
}
