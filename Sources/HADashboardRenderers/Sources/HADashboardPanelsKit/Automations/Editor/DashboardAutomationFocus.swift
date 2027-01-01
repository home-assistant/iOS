import Foundation

/// Which block of an automation (a trigger, a condition or an action) is edited in the inspector.
/// It follows its block as the lists around it change: a block moved, or pushed down by another,
/// stays the one that is edited, and one that is deleted closes the inspector.
struct DashboardAutomationFocus: Equatable {
    /// Where a block is: in which of the configuration's lists, and at which place.
    struct Block: Equatable {
        /// Told apart from every other time a block was opened, so an editor starts afresh.
        let id: UUID
        let list: String
        var index: Int
    }

    /// The block last opened: it stays while the inspector closes, which goes on drawing it.
    private(set) var block: Block?
    private(set) var isShown = false

    mutating func open(_ index: Int, in list: String) {
        if !isFocused(index, in: list) {
            block = Block(id: UUID(), list: list, index: index)
        }
        isShown = true
    }

    mutating func close() {
        isShown = false
    }

    func isFocused(_ index: Int, in list: String) -> Bool {
        isShown && block?.list == list && block?.index == index
    }

    /// A block was added at a place of a list.
    mutating func inserted(at index: Int, in list: String) {
        guard let block, block.list == list, block.index >= index else {
            return
        }
        self.block?.index += 1
    }

    mutating func removed(at index: Int, from list: String) {
        guard let block, block.list == list, block.index >= index else {
            return
        }
        if block.index == index {
            self.block = nil
            isShown = false
        } else {
            self.block?.index -= 1
        }
    }

    /// Two blocks of a list changed places.
    mutating func swapped(_ first: Int, _ second: Int, in list: String) {
        guard let block, block.list == list else {
            return
        }
        if block.index == first {
            self.block?.index = second
        } else if block.index == second {
            self.block?.index = first
        }
    }

    /// A block of a list was dragged to another place of it.
    mutating func moved(from source: Int, to destination: Int, in list: String) {
        guard let block, block.list == list else {
            return
        }
        if block.index == source {
            self.block?.index = destination
        } else if source < block.index, destination >= block.index {
            self.block?.index -= 1
        } else if source > block.index, destination <= block.index {
            self.block?.index += 1
        }
    }
}
