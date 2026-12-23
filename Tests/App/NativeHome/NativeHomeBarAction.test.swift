@testable import HomeAssistant
import SFSafeSymbols
import SwiftUI
import Testing

/// What a page of the native home offers in its bar besides the profile and the bell: the search
/// unless the tab bar has it, Assist where the server has it, the page's editor where there is
/// one, always in that order.
struct NativeHomeBarActionTests {
    @Test func theActionsAreTheBarsInItsOrder() {
        #expect(NativeHomeBarAction.allCases.map(\.rawValue) == ["search", "assist", "edit"])
        #expect(NativeHomeBarAction.allCases.map(\.id) == ["search", "assist", "edit"])
        #expect(NativeHomeBarAction.allCases.map(\.icon) == [
            Image(systemSymbol: .magnifyingglass),
            Image("message-processing-outline"),
            Image(systemSymbol: .pencil),
        ])
    }

    @Test(arguments: [
        // Assist, an editor, the search tab: what the bar offers.
        (true, true, false, [NativeHomeBarAction.search, .assist, .edit]),
        (true, false, false, [.search, .assist]),
        (false, true, false, [.search, .edit]),
        (false, false, false, [.search]),
        (true, true, true, [.assist, .edit]),
        (true, false, true, [.assist]),
        (false, true, true, [.edit]),
        (false, false, true, []),
    ])
    func theBarOffers(hasAssist: Bool, hasEditor: Bool, tabBarHasSearch: Bool, actions: [NativeHomeBarAction]) {
        #expect(
            NativeHomeBarAction.offered(hasAssist: hasAssist, hasEditor: hasEditor, tabBarHasSearch: tabBarHasSearch)
                == actions
        )
    }

    /// The editor stays longest, then Assist, then the search; the profile and the bell are above
    /// them all.
    @available(iOS 27.0, *)
    @Test func whatTheBarPutsAwayFirstIsTheSearchThenAssistThenTheEditor() {
        #expect(NativeHomeBarAction.edit.visibilityPriority == .automatic)
        #expect(NativeHomeBarAction.assist.visibilityPriority == ToolbarItemVisibilityPriority(lowerThan: .automatic))
        #expect(NativeHomeBarAction.search.visibilityPriority == .low)
        #expect(NativeHomeBarAction.allCases.allSatisfy { $0.visibilityPriority != .high })
    }
}
