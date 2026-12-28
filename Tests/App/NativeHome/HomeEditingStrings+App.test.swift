import Foundation
import HADashboardKit
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words the editors around the home dashboard say in the app's language: every one is
/// there, in English it is the kit's own, and the ones that name something name it.
@MainActor
struct HomeEditingStringsAppTests {
    private let strings = HomeEditingStrings.app(
        colorName: { $0 == .teal ? "Turquoise" : $0.englishName }
    )
    private let english = HomeEditingStrings()
    /// What the frontend says differently since the kit's own words were written.
    private let reworded: Set = ["suggestedEntitiesDisabledDescription"]

    @Test func everyWordIsThereAndIsTheKitsOwnInEnglish() {
        let children = Array(Mirror(reflecting: strings).children)
        let defaults = Array(Mirror(reflecting: english).children)
        #expect(children.count == 55)
        var sentences = 0
        for (child, original) in zip(children, defaults) {
            guard let text = child.value as? String else {
                continue
            }
            sentences += 1
            #expect(!text.isEmpty, "\(child.label ?? "") is empty")
            // A key that is not in the table comes back as the key itself.
            #expect(!text.hasPrefix("native_home."), "\(child.label ?? "")")
            guard !reworded.contains(child.label ?? "") else {
                continue
            }
            #expect(text == original.value as? String, "\(child.label ?? "")")
        }
        // The rest are the two sentences with a link in them and the two sets of names.
        #expect(sentences == 51)
    }

    @Test func theSentencesWithALinkCarryItsWords() {
        #expect(strings.areasHint("areas page") == english.areasHint("areas page"))
        #expect(strings.areasHint("X").hasSuffix("on the X."))
        #expect(
            strings.newOverviewExistingDashboardsDescription("dashboard settings")
                == english.newOverviewExistingDashboardsDescription("dashboard settings")
        )
    }

    @Test func theSummariesAndColoursAreNamed() {
        for key in HomeShortcutSummaryKey.defaults {
            #expect(strings.summaryName(key) == english.summaryName(key), "\(key.rawValue)")
        }
        #expect(strings.summaryNames.count == HomeShortcutSummaryKey.defaults.count)
        #expect(strings.colorName(.teal) == "Turquoise")
        #expect(strings.colorName(.red) == "Red")
        #expect(strings.colorNames.count == RegistriesThemeColor.palette.count)
    }

    @Test func theWordsAreMadeOnceWithTheOthers() {
        let words = NativeHomeWords.current
        #expect(words.homeEditing.editorTitle == FrontendStrings.uiPanelHomeEditorTitle)
        #expect(words.homeEditing.colorName(.amber) == words.registries.colorName(.amber))
    }
}
