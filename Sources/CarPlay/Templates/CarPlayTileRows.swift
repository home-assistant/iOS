#if !os(macOS)
import CarPlay

/// Rows of tiles which are kept while the number of tiles stays the same, and of which only those
/// with a tile that changed are sent to CarPlay again.
@available(iOS 26.0, macOS 26.0, *)
final class CarPlayTileRows {
    typealias Select = (_ completion: @escaping () -> Void) -> Void

    private(set) var rows: [CPListImageRowItem] = []
    private var tiles: [CarPlayTile] = []
    private var elements: [CPListImageRowItemCondensedElement] = []
    private var selections: [Select] = []

    /// - Parameter items: the tiles, and what selecting each of them does.
    func show(_ items: [(tile: CarPlayTile, select: Select)]) -> [CPListImageRowItem] {
        let newTiles = items.map(\.tile)
        selections = items.map(\.select)
        defer { tiles = newTiles }
        guard newTiles.count == tiles.count else {
            rebuild(newTiles)
            return rows
        }

        var changedRows: Set<Int> = []
        for (index, tile) in newTiles.enumerated() where tile != tiles[index] {
            elements[index] = tile.makeElement()
            changedRows.insert(index / CarPlayCondensedEntitiesGroup.size)
        }
        // Changing an element itself left its old state on screen on pages opened from another one.
        for row in changedRows {
            rows[row].elements = Array(elements[range(ofRow: row)])
        }
        return rows
    }

    private func range(ofRow row: Int) -> Range<Int> {
        let size = CarPlayCondensedEntitiesGroup.size
        return row * size ..< min((row + 1) * size, elements.count)
    }

    private func rebuild(_ tiles: [CarPlayTile]) {
        let size = CarPlayCondensedEntitiesGroup.size
        elements = tiles.map { $0.makeElement() }
        rows = stride(from: 0, to: tiles.count, by: size).map { start in
            let row = CPListImageRowItem(
                text: nil,
                condensedElements: Array(elements[range(ofRow: start / size)]),
                allowsMultipleLines: true
            )
            row.listImageRowHandler = { [weak self] row, index, completion in
                self?.select(at: index, in: row, completion: completion) ?? completion()
            }
            return row
        }
    }

    /// Looked up when it is selected: what a tile does can change with its state.
    ///
    /// CarPlay can still show rows that were replaced, whose tiles are not these.
    private func select(at index: Int, in row: CPListImageRowItem, completion: @escaping () -> Void) {
        guard let rowIndex = rows.firstIndex(where: { $0 === row }) else { return completion() }
        let range = range(ofRow: rowIndex)
        guard range.indices.contains(range.lowerBound + index) else { return completion() }
        selections[range.lowerBound + index](completion)
    }
}
#endif
