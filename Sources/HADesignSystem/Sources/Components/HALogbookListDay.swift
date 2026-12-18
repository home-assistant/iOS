#if !os(watchOS)
import SwiftUI

/// The rows of the activity page that happened on one day, under its title.
public struct HALogbookListDay: Identifiable {
    public let id: String
    /// "Today · December 18, 2026".
    public let title: String
    public let entries: [HALogbookListEntry]

    public init(id: String, title: String, entries: [HALogbookListEntry]) {
        self.id = id
        self.title = title
        self.entries = entries
    }
}
#endif
