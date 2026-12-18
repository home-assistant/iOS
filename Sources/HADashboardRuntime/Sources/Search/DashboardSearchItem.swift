import Foundation
import HAIconic

/// One thing a search can find: what it is called, a line about it, and where it leads.
public struct DashboardSearchItem: Identifiable, Hashable, Sendable {
    public let kind: DashboardSearchKind
    public let target: DashboardSearchTarget
    public let title: String
    /// Where it is or what it is about, shown under its title: an entity's area and device.
    public let secondary: String?
    /// More it is found by without showing them: an entity's id, what a page is about.
    public let keywords: [String]
    public let icon: MaterialDesignIcons?

    public var id: DashboardSearchTarget { target }

    public init(
        kind: DashboardSearchKind,
        target: DashboardSearchTarget,
        title: String,
        secondary: String? = nil,
        keywords: [String] = [],
        icon: MaterialDesignIcons? = nil
    ) {
        self.kind = kind
        self.target = target
        self.title = title
        self.secondary = secondary
        self.keywords = keywords
        self.icon = icon
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.target == rhs.target && lhs.title == rhs.title && lhs.secondary == rhs.secondary
            && lhs.keywords == rhs.keywords && lhs.kind == rhs.kind
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(target)
    }
}
