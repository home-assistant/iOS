import Foundation
import HADashboardKit
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words the dashboards' pages say in the app's language: every one is there, in English it
/// is the kit's own, and the ones that name or count something say it.
@MainActor
struct DashboardsStringsAppTests {
    private let strings = DashboardsStrings.app
    private let english = DashboardsStrings()
    private typealias Words = L10n.NativeHome.Dashboards

    /// What a value of the words says as it stands: a sentence, or a fixed set's words. `nil`
    /// for a sentence with something to name or count, which the tests below make.
    private static func texts(of value: Any) -> [String: String]? {
        switch value {
        case let text as String: ["": text]
        case let words as [String: String]: words
        default: nil
        }
    }

    @Test func everyWordIsThereAndIsTheKitsOwnInEnglish() {
        let groups: [(String, Any, Any, Int)] = [
            ("common", strings.common, english.common, 14),
            ("management", strings.management, english.management, 74),
            ("myLinks", strings.myLinks, english.myLinks, 8),
            ("profile", strings.profile, english.profile, 13),
            ("energy", strings.energy, english.energy, 16),
        ]
        var sentences = 0
        for (name, group, kit, count) in groups {
            let children = Array(Mirror(reflecting: group).children)
            let defaults = Array(Mirror(reflecting: kit).children)
            #expect(children.count == count, "\(name)")
            for (child, original) in zip(children, defaults) {
                guard let texts = Self.texts(of: child.value) else {
                    continue
                }
                sentences += 1
                #expect(!texts.isEmpty, "\(name).\(child.label ?? "") has no words")
                #expect(texts.values.allSatisfy { !$0.isEmpty }, "\(name).\(child.label ?? "") is empty")
                // A key that is not in the table comes back as the key itself.
                #expect(texts.values.allSatisfy { !$0.hasPrefix("native_home.") }, "\(name).\(child.label ?? "")")
                #expect(texts == Self.texts(of: original.value), "\(name).\(child.label ?? "")")
            }
        }
        // The rest are the sentences that name or count something, and the energy issues.
        #expect(sentences == 114)
    }

    @Test func theSentencesThatNameSomethingNameIt() {
        let management = strings.management
        #expect(
            management.confirmDeleteTitle("Garden") == FrontendStrings
                .format(
                    FrontendStrings.uiPanelConfigLovelaceDashboardsConfirmDeleteTitle,
                    ["dashboard_title": "Garden"]
                )
        )
        #expect(management.confirmDeleteTitle("Garden") == english.management.confirmDeleteTitle("Garden"))
        #expect(management.duplicateTitle("Garden") == english.management.duplicateTitle("Garden"))
        #expect(management.duplicateTitle("Garden").contains("Garden"))
        #expect(management.resourceConfirmDeleteText("/a.js") == english.management.resourceConfirmDeleteText("/a.js"))
        #expect(management.takeControlFailed("no") == english.management.takeControlFailed("no"))
        #expect(strings.myLinks.componentNotLoaded("energy") == english.myLinks.componentNotLoaded("energy"))
        #expect(strings.myLinks.componentNotLoaded("energy").contains("energy"))
        #expect(strings.profile.hide("Map") == english.profile.hide("Map"))
        #expect(
            strings.profile.show("Map") == FrontendStrings
                .format(FrontendStrings.uiComponentsItemsDisplayEditorShow, ["label": "Map"])
        )
        #expect(strings.profile.mfaStepDone("totp") == english.profile.mfaStepDone("totp"))
        #expect(strings.energy.setupStep(2, 4) == english.energy.setupStep(2, 4))
        #expect(strings.energy.setupStep(2, 4) == FrontendStrings.format(
            FrontendStrings.uiPanelEnergySetupStep,
            ["step": 2, "steps": 4]
        ))
        #expect(strings.energy.suggestionsTitle(1) == Words.Energy.SuggestionsTitle.one(1))
        #expect(strings.energy.suggestionsTitle(3) == Words.Energy.SuggestionsTitle.other(3))
    }

    /// The website's address is not a word: it stays the kit's.
    @Test func theFAQsAddressIsNotTranslated() {
        #expect(strings.myLinks.faqAddress == english.myLinks.faqAddress)
        #expect(strings.myLinks.faqLink == FrontendStrings.uiPanelMyFaqLink)
    }

    @Test func theEnergyWordsAreKeyedAsTheFrontendKeysThem() {
        let words = strings.energy.words
        #expect(words.count == english.energy.words.count)
        #expect(words == english.energy.words)
        #expect(words["grid.title"] == FrontendStrings.uiPanelConfigEnergyGridTitle)
        #expect(strings.energy.text("save_config_failed", ["error": "no"]).contains("no"))
        #expect(strings.energy.saveFailed("no") == english.energy.saveFailed("no"))
        // The few the app has no translation of are the kit's own.
        let untranslated = words.filter { $0.value.contains("plural,") }
        #expect(untranslated.count == 7)
    }

    @Test func everyEnergyIssueHasItsTitleAndDescription() {
        let issues = strings.energy.issues
        #expect(issues.count == 17)
        #expect(Set(issues.keys) == Set(english.energy.issues.keys))
        for (type, words) in issues {
            #expect(words.title == english.energy.issues[type]?.title, "\(type)")
            #expect(words.description == english.energy.issues[type]?.description, "\(type)")
            #expect(!words.title.hasPrefix("native_home."), "\(type)")
        }
        #expect(
            issues["entity_negative_state"]?.title == Words.Energy.Issues.EntityNegativeState.title
        )
    }
}
