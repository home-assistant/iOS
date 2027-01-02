import Foundation

/// An item the watch shows, with its place in the whole list. The list may hold others, of a server that is
/// hidden from the watch.
public struct VisibleMagicItem: Identifiable {
    /// Unique among the items of the list, also when one is in it twice.
    public let id: String
    /// Where the item is in the stored list.
    public let index: Int
    public let item: MagicItem

    /// Changes with the item's content as well. For the rows that keep the item they were created with, and
    /// have to be new ones to show it edited.
    public var rowId: String {
        "\(id)|\(item.contentHash)"
    }
}
