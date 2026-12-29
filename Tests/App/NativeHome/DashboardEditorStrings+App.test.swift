import Foundation
import HADashboardKit
import HADashboardRuntimeKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words of the dashboard editor in the app's language: every one is there, and in English it
/// is the kit's own.
@MainActor
struct DashboardEditorStringsAppTests {
    private let strings = DashboardEditorStrings.app
    private let english = DashboardEditorStrings()

    @Test func everyWordIsThereAndIsTheKitsOwnInEnglish() {
        let children = Array(Mirror(reflecting: strings).children)
        let defaults = Array(Mirror(reflecting: english).children)
        #expect(children.count == 139)
        var sentences = 0
        for (child, original) in zip(children, defaults) {
            guard let text = child.value as? String else {
                continue
            }
            sentences += 1
            #expect(!text.isEmpty, "\(child.label ?? "") is empty")
            // A key that is not in the table comes back as the key itself.
            #expect(!text.hasPrefix("native_home."), "\(child.label ?? "")")
            #expect(text == original.value as? String, "\(child.label ?? "")")
        }
        // The rest are the five sentences that name something and the layouts' names.
        #expect(sentences == 133)
    }

    @Test func theSentencesThatNameSomethingNameIt() {
        #expect(strings.failedToApply("Nope") == english.failedToApply("Nope"))
        #expect(strings.viewsHeading("Garden") == english.viewsHeading("Garden"))
        #expect(strings.namedViewConfiguration("Garden") == english.namedViewConfiguration("Garden"))
        for content in [DashboardItemKind.card, .section, nil] {
            #expect(strings.deleteNamedView("Garden", content) == english.deleteNamedView("Garden", content))
            #expect(strings.deleteUnnamedView(content) == english.deleteUnnamedView(content))
        }
    }

    @Test func theLayoutsAreNamed() {
        #expect(strings.layoutNames == english.layoutNames)
    }

    @Test func theWordsAreMadeOnceWithTheOthers() {
        let first = NativeHomeWords.current.dashboardEditor
        let second = NativeHomeWords.current.dashboardEditor
        #expect(first === second)
    }
}
