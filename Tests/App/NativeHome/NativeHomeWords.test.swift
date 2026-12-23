import HADashboardKit
@testable import HomeAssistant
import Shared
import Testing

/// The pages' words are made once and handed out again, and made anew only when the debug menu's
/// switch that shows the translations' keys is flipped.
///
/// `.serialized`: the tests read and replace the one set the app keeps.
@MainActor
@Suite(.serialized)
struct NativeHomeWordsTests {
    @Test func theSameWordsAreHandedOutEachTime() {
        let first = NativeHomeWords.words(showingTranslationKeys: false)
        let second = NativeHomeWords.words(showingTranslationKeys: false)

        #expect(first === second)
        #expect(first.panel === second.panel)
        #expect(!first.showsTranslationKeys)
    }

    @Test func theWordsAreMadeAgainWhenTheKeysAreSwitched() {
        let text = NativeHomeWords.words(showingTranslationKeys: false)
        let keys = NativeHomeWords.words(showingTranslationKeys: true)

        #expect(keys !== text)
        #expect(keys.panel !== text.panel)
        #expect(keys.showsTranslationKeys)
        #expect(NativeHomeWords.words(showingTranslationKeys: true) === keys)
        // Back to the text: the next reader gets a set made for it, and keeps it.
        let again = NativeHomeWords.words(showingTranslationKeys: false)
        #expect(again !== keys)
        #expect(NativeHomeWords.words(showingTranslationKeys: false) === again)
    }

    @Test func theWordsAreTheAppsTranslations() {
        let words = NativeHomeWords.words(showingTranslationKeys: false)

        #expect(words.panel.startup.details == DashboardPanelStrings.app.startup.details)
    }

    @Test func theCurrentWordsFollowTheDebugSwitch() {
        let showsKeys = prefs.bool(forKey: NativeHomeWords.translationKeysDefault)

        let current = NativeHomeWords.current

        #expect(current.showsTranslationKeys == showsKeys)
        #expect(current === NativeHomeWords.words(showingTranslationKeys: showsKeys))
    }
}
