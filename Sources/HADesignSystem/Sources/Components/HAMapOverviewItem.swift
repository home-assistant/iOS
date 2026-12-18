#if !os(watchOS)
import HAIconic
import SwiftUI

/// A row of a map's overview drawer: a person, a device or a zone.
public struct HAMapOverviewItem: Identifiable {
    /// What stands for it at the start of its row.
    public enum Avatar {
        /// A person's initials.
        case initials(String)
        /// An entity's icon.
        case icon(MaterialDesignIcons)
        /// A zone: its icon on its colour.
        case zone(MaterialDesignIcons, Color)
    }

    public let id: String
    public let name: String
    /// "Away · 5 min. ago", "2 people".
    public let supporting: String
    public let avatar: Avatar
    /// A person who does not say where they are, in the secondary colour.
    public let isDimmed: Bool

    public init(id: String, name: String, supporting: String, avatar: Avatar, isDimmed: Bool = false) {
        self.id = id
        self.name = name
        self.supporting = supporting
        self.avatar = avatar
        self.isDimmed = isDimmed
    }
}

/// One step of the selected entity's activity in a map's overview drawer.
public struct HAMapActivityEntry: Identifiable {
    public let id: String
    /// The state it went into, or "Entered"/"Left" for a zone's people.
    public let title: String
    /// "6:00 PM · 2 hours ago".
    public let line: String
    /// The zone it was in, or the person, drawn at its start; none draws the rail.
    public let avatar: HAMapOverviewItem.Avatar?

    public init(id: String, title: String, line: String, avatar: HAMapOverviewItem.Avatar? = nil) {
        self.id = id
        self.title = title
        self.line = line
        self.avatar = avatar
    }
}
#endif
