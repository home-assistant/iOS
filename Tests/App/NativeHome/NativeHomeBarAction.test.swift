@testable import HomeAssistant
import SFSafeSymbols
import SwiftUI
import Testing

/// What a page of the native home offers in its bar besides the profile and the bell: adding to
/// Home Assistant where the page offers it, the search unless the tab bar has it, Assist where the
/// server has it, the page's editor where there is one, always in that order.
struct NativeHomeBarActionTests {
    @Test func theActionsAreTheBarsInItsOrder() {
        #expect(NativeHomeBarAction.allCases.map(\.rawValue) == ["add", "search", "assist", "edit"])
        #expect(NativeHomeBarAction.allCases.map(\.id) == ["add", "search", "assist", "edit"])
        #expect(NativeHomeBarAction.allCases.map(\.icon) == [
            Image(systemSymbol: .plus),
            Image(systemSymbol: .magnifyingglass),
            Image("message-processing-outline"),
            Image(systemSymbol: .pencil),
        ])
    }

    @Test(arguments: [
        // Adding, Assist, an editor, the search tab: what the bar offers.
        (false, true, true, false, [NativeHomeBarAction.search, .assist, .edit]),
        (false, true, false, false, [.search, .assist]),
        (false, false, true, false, [.search, .edit]),
        (false, false, false, false, [.search]),
        (false, true, true, true, [.assist, .edit]),
        (false, true, false, true, [.assist]),
        (false, false, true, true, [.edit]),
        (false, false, false, true, []),
        (true, true, true, false, [.add, .search, .assist, .edit]),
        (true, false, false, true, [.add]),
    ])
    func theBarOffers(
        canAdd: Bool,
        hasAssist: Bool,
        hasEditor: Bool,
        tabBarHasSearch: Bool,
        actions: [NativeHomeBarAction]
    ) {
        #expect(
            NativeHomeBarAction.offered(
                canAdd: canAdd,
                hasAssist: hasAssist,
                hasEditor: hasEditor,
                tabBarHasSearch: tabBarHasSearch
            ) == actions
        )
    }

    /// On a narrow screen Assist and the editor share the "…" menu; one of them alone stays a button,
    /// and so does everything on a wide screen.
    @Test(arguments: [
        ([NativeHomeBarAction.add, .search, .assist, .edit], true, [NativeHomeBarAction.assist, .edit]),
        ([.assist, .edit], true, [.assist, .edit]),
        ([.add, .search, .assist], true, []),
        ([.add, .search, .edit], true, []),
        ([], true, []),
        ([.add, .search, .assist, .edit], false, []),
    ])
    func theMenuGathers(actions: [NativeHomeBarAction], isCompact: Bool, gathered: [NativeHomeBarAction]) {
        #expect(
            NativeHomeBarAction.gathered(actions, isCompact: isCompact, hasCloseButton: false) == gathered
        )
    }

    /// Next to a close button the title has less room, and the search goes in the menu too.
    @Test(arguments: [
        ([NativeHomeBarAction.add, .search, .assist], true, [NativeHomeBarAction.search, .assist]),
        ([.search, .assist, .edit], true, [.search, .assist, .edit]),
        ([.add, .search], true, []),
        ([.search, .assist], false, []),
    ])
    func theMenuGathersTheSearchNextToACloseButton(
        actions: [NativeHomeBarAction],
        isCompact: Bool,
        gathered: [NativeHomeBarAction]
    ) {
        #expect(
            NativeHomeBarAction.gathered(actions, isCompact: isCompact, hasCloseButton: true) == gathered
        )
    }

    /// The editor stays longest, then adding, then Assist, then the search; the profile and the bell
    /// are above them all.
    @available(iOS 27.0, *)
    @Test func whatTheBarPutsAwayFirstIsTheSearchAndLastTheEditor() {
        #expect(NativeHomeBarAction.edit.visibilityPriority == .automatic)
        let belowTheEditor = ToolbarItemVisibilityPriority(lowerThan: .automatic)
        #expect(NativeHomeBarAction.add.visibilityPriority == belowTheEditor)
        #expect(
            NativeHomeBarAction.assist
                .visibilityPriority == ToolbarItemVisibilityPriority(lowerThan: belowTheEditor)
        )
        #expect(NativeHomeBarAction.search.visibilityPriority == .low)
        #expect(NativeHomeBarAction.allCases.allSatisfy { $0.visibilityPriority != .high })
    }
}
