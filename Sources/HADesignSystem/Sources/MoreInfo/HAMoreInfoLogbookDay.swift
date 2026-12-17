#if !os(watchOS)
import Foundation

/// The entries of one day of an entity's activity, under the day's name.
public struct HAMoreInfoLogbookDay: Identifiable {
    public let id: String
    /// "Today · December 17, 2026".
    public let title: String
    public let entries: [HAMoreInfoLogbookEntry]

    public init(id: String, title: String, entries: [HAMoreInfoLogbookEntry]) {
        self.id = id
        self.title = title
        self.entries = entries
    }
}
#endif
