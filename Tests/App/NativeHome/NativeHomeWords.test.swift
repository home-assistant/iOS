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
        #expect(first.registries === second.registries)
        #expect(first.systemPages === second.systemPages)
        #expect(first.dashboards === second.dashboards)
        #expect(first.automations === second.automations)
        #expect(first.voice === second.voice)
        #expect(first.integrations === second.integrations)
        #expect(first.apps === second.apps)
        #expect(first.homeEditing === second.homeEditing)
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
        #expect(words.registries.save == RegistriesStrings.app.save)
        #expect(words.voice.title == DashboardVoiceStrings.app.title)
        #expect(words.systemPages === DashboardSystemPagesStrings.app)
        #expect(words.apps === DashboardAppsStrings.app)
    }

    /// The app has no words for the device classes: the server's translations do.
    @Test func theDeviceClassesAreNamedAsTheServerDoes() {
        let words = NativeHomeWords.words(showingTranslationKeys: false)
        NativeHomeWords.nameDeviceClasses(in: ["component.cover.entity_component.garage.name": "Garagedeur"])

        #expect(words.registries.entities.deviceClassName("cover", "garage") == "Garagedeur")
        // What the server has no word for is said in English.
        #expect(words.registries.entities.deviceClassName("sensor", "carbon_dioxide") == "Carbon dioxide")

        // A server whose translations are not read yet takes no name away.
        NativeHomeWords.nameDeviceClasses(in: [:])
        #expect(words.registries.entities.deviceClassName("cover", "garage") == "Garagedeur")

        // Words made anew have the names too.
        let keys = NativeHomeWords.words(showingTranslationKeys: true)
        #expect(keys.registries.entities.deviceClassName("cover", "garage") == "Garagedeur")
    }

    @Test func theCurrentWordsFollowTheDebugSwitch() {
        let showsKeys = prefs.bool(forKey: NativeHomeWords.translationKeysDefault)

        let current = NativeHomeWords.current

        #expect(current.showsTranslationKeys == showsKeys)
        #expect(current === NativeHomeWords.words(showingTranslationKeys: showsKeys))
    }
}
