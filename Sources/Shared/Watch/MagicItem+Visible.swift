import Foundation
import SwiftUI

public extension [MagicItem] {
    /// The items that are not of one of these servers, in order.
    func visible(hidingServerIds hidden: Set<String>) -> [VisibleMagicItem] {
        keyedItems.enumerated().compactMap { index, entry in
            hidden.contains(entry.item.serverId)
                ? nil
                : VisibleMagicItem(id: entry.key, index: index, item: entry.item)
        }
    }

    /// Moves items by their places among the visible ones, leaving the hidden ones in the list.
    mutating func moveVisible(
        fromOffsets source: IndexSet,
        toOffset destination: Int,
        hidingServerIds hidden: Set<String>
    ) {
        let indices = visible(hidingServerIds: hidden).map(\.index)
        guard let last = indices.last, source.allSatisfy(indices.indices.contains),
              (0 ... indices.count).contains(destination) else { return }
        move(
            fromOffsets: IndexSet(source.map { indices[$0] }),
            toOffset: destination < indices.count ? indices[destination] : last + 1
        )
    }

    /// Removes items by their places among the visible ones.
    mutating func removeVisible(atOffsets offsets: IndexSet, hidingServerIds hidden: Set<String>) {
        let indices = visible(hidingServerIds: hidden).map(\.index)
        remove(atOffsets: IndexSet(offsets.filter(indices.indices.contains).map { indices[$0] }))
    }
}
