@testable import HADashboardPanelsKit
import Testing

/// The inspector follows its block through what happens to the list the block is in.
struct DashboardAutomationFocusTests {
    private func focus(on index: Int) -> DashboardAutomationFocus {
        var focus = DashboardAutomationFocus()
        focus.open(index, in: "triggers")
        return focus
    }

    @Test func opensAndClosesABlock() {
        var focus = focus(on: 1)
        #expect(focus.isShown)
        #expect(focus.isFocused(1, in: "triggers"))
        #expect(!focus.isFocused(1, in: "actions"))
        focus.close()
        #expect(!focus.isShown)
        #expect(!focus.isFocused(1, in: "triggers"))
        // It is still drawn while the inspector closes.
        #expect(focus.block?.index == 1)
    }

    @Test func startsAfreshOnlyForAnotherBlock() {
        var focus = focus(on: 1)
        let first = focus.block?.id
        focus.open(1, in: "triggers")
        #expect(focus.block?.id == first)
        focus.open(1, in: "actions")
        #expect(focus.block?.id != first)
    }

    @Test(arguments: [(0, 3), (2, 3), (3, 2)])
    func followsABlockAddedToItsList(at index: Int, expected: Int) {
        var focus = focus(on: 2)
        focus.inserted(at: index, in: "actions")
        #expect(focus.block?.index == 2)
        focus.inserted(at: index, in: "triggers")
        #expect(focus.block?.index == expected)
    }

    @Test func followsABlockRemovedFromItsList() {
        var focus = focus(on: 2)
        focus.removed(at: 3, from: "triggers")
        focus.removed(at: 0, from: "actions")
        #expect(focus.block?.index == 2)
        focus.removed(at: 0, from: "triggers")
        #expect(focus.block?.index == 1)
        #expect(focus.isShown)
        focus.removed(at: 1, from: "triggers")
        #expect(focus.block == nil)
        #expect(!focus.isShown)
    }

    @Test(arguments: [(2, 1, 1), (1, 2, 1), (0, 1, 2)])
    func followsBlocksThatChangePlaces(first: Int, second: Int, expected: Int) {
        var focus = focus(on: 2)
        focus.swapped(first, second, in: "actions")
        #expect(focus.block?.index == 2)
        focus.swapped(first, second, in: "triggers")
        #expect(focus.block?.index == expected)
    }

    @Test(arguments: [(2, 0, 0), (0, 2, 1), (0, 3, 1), (3, 2, 3), (3, 0, 3), (0, 1, 2), (3, 4, 2)])
    func followsABlockThatWasDragged(from source: Int, to destination: Int, expected: Int) {
        var focus = focus(on: 2)
        focus.moved(from: source, to: destination, in: "actions")
        #expect(focus.block?.index == 2)
        focus.moved(from: source, to: destination, in: "triggers")
        #expect(focus.block?.index == expected)
    }
}
