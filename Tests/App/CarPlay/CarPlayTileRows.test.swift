import CarPlay
@testable import HomeAssistant
import Shared
import Testing
import UIKit

@MainActor
struct CarPlayTileRowsTests {
    private func tile(_ title: String) -> CarPlayTile {
        CarPlayTile(icon: .lightbulbIcon, iconColor: .red, title: title)
    }

    @available(iOS 26.0, *)
    @Test func onlyTheTileThatChangedIsRedrawn() throws {
        let sut = CarPlayTileRows()
        var tiles = (0 ... CarPlayCondensedEntitiesGroup.size).map { tile("\($0)") }
        let rows = sut.show(tiles.map { (tile: $0, select: { $0() }) })
        #expect(rows.count == 2)
        let before = rows.map(\.elements)

        tiles[0].title = "New"
        let updated = sut.show(tiles.map { (tile: $0, select: { $0() }) })

        #expect(updated.map(ObjectIdentifier.init) == rows.map(ObjectIdentifier.init))
        let first = try #require(rows[0].elements[0] as? CPListImageRowItemCondensedElement)
        #expect(first.title == "New")
        // A change to the element itself is not always shown.
        #expect(first !== before[0][0])
        #expect(rows[0].elements[1] === before[0][1])
        #expect(rows[1].elements[0] === before[1][0])
    }

    @available(iOS 26.0, *)
    @Test func aTapDoesWhatTheTileIsForNow() {
        let sut = CarPlayTileRows()
        var selected: [String] = []
        let show = { (names: [String]) in
            sut.show(names.map { name in
                (tile: tile("Tile"), select: { completion in
                    selected.append(name)
                    completion()
                })
            })
        }
        let rows = show(["a", "b"])
        _ = show(["c", "d"])
        var completions = 0
        rows[0].listImageRowHandler?(rows[0], 1) { completions += 1 }
        rows[0].listImageRowHandler?(rows[0], 5) { completions += 1 }
        #expect(selected == ["d"])
        #expect(completions == 2)
    }

    /// CarPlay replaces a list's rows a moment later, and a tap can still come from the old ones.
    @available(iOS 26.0, *)
    @Test func aTapOnARowThatWasReplacedDoesNothing() {
        let sut = CarPlayTileRows()
        var selections = 0
        let show = { (count: Int) in
            sut.show((0 ..< count).map { _ in
                (tile: tile("Tile"), select: { completion in
                    selections += 1
                    completion()
                })
            })
        }
        let old = show(CarPlayCondensedEntitiesGroup.size + 1)
        _ = show(1)
        var completions = 0
        for row in old {
            row.listImageRowHandler?(row, 0) { completions += 1 }
        }
        #expect(selections == 0)
        #expect(completions == 2)
    }
}
