import Foundation
@testable import Shared
import Testing

/// The items the watch shows when a server is hidden, which stay in the list it sends back.
struct VisibleMagicItemsTests {
    private static let hidden: Set<String> = ["hidden"]

    private func item(_ id: String, server: String = "shown") -> MagicItem {
        MagicItem(id: id, serverId: server, type: .entity)
    }

    /// a, (x), b, (y), c
    private var items: [MagicItem] {
        [item("a"), item("x", server: "hidden"), item("b"), item("y", server: "hidden"), item("c")]
    }

    @Test func leavesOutTheHiddenServersItems() {
        let visible = items.visible(hidingServerIds: Self.hidden)
        #expect(visible.map(\.item.id) == ["a", "b", "c"])
        #expect(visible.map(\.index) == [0, 2, 4])
        #expect(items.visible(hidingServerIds: []).count == 5)
    }

    @Test func aFolderHasNoServerToHide() {
        let folder = MagicItem(id: "folder", serverId: "", type: .folder)
        #expect([folder].visible(hidingServerIds: Self.hidden).count == 1)
    }

    @Test func anItemThatIsThereTwiceKeepsItsOwnIdentity() {
        let visible = [item("a"), item("a")].visible(hidingServerIds: Self.hidden)
        #expect(Set(visible.map(\.id)).count == 2)
    }

    @Test(arguments: [
        (from: 0, to: 2, expected: ["b", "a", "c"]),
        (from: 0, to: 3, expected: ["b", "c", "a"]),
        (from: 2, to: 0, expected: ["c", "a", "b"]),
        (from: 1, to: 0, expected: ["b", "a", "c"]),
    ])
    func movesAmongTheVisibleOnes(from: Int, to: Int, expected: [String]) {
        var items = items
        items.moveVisible(fromOffsets: IndexSet(integer: from), toOffset: to, hidingServerIds: Self.hidden)
        #expect(items.visible(hidingServerIds: Self.hidden).map(\.item.id) == expected)
        #expect(Set(items.map(\.id)) == ["a", "b", "c", "x", "y"])
    }

    /// The first one moved up, and the last one down.
    @Test(arguments: [(from: 0, to: -1), (from: 2, to: 4), (from: 5, to: 0)])
    func aMoveToNowhereChangesNothing(from: Int, to: Int) {
        var items = items
        items.moveVisible(fromOffsets: IndexSet(integer: from), toOffset: to, hidingServerIds: Self.hidden)
        #expect(items.map(\.id) == ["a", "x", "b", "y", "c"])
    }

    @Test func removesTheVisibleOneAtAPlace() {
        var items = items
        items.removeVisible(atOffsets: IndexSet(integer: 1), hidingServerIds: Self.hidden)
        #expect(items.map(\.id) == ["a", "x", "y", "c"])
    }
}
