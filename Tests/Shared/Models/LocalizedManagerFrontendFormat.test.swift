@testable import Shared
import Testing

struct LocalizedManagerFrontendFormatTests {
    private static let inProgress = "ui::panel::config::zwave_js::update_firmware::in_progress"

    private func manager(translating key: String, to translation: String) -> LocalizedManager {
        let manager = LocalizedManager()
        manager.add(stringProvider: { $0.table == "Frontend" && $0.key == key ? translation : nil })
        return manager
    }

    @Test func aPercentSignSurvivesBeingReadAsAFormat() {
        let translation = "{device}: {progress}%"
        let manager = manager(translating: Self.inProgress, to: translation)

        #expect(String(format: manager.frontendFormat(Self.inProgress, "Frontend")) == translation)
        #expect(manager.frontend(Self.inProgress) == translation)
    }

    @Test func twoApostrophesAreOne() {
        let manager = manager(translating: "ui::common::save", to: "Save ''scripts.yaml''")
        #expect(manager.frontendFormat("ui::common::save", "Frontend") == "Save 'scripts.yaml'")
    }

    @Test func aTranslationThatLeavesOutAnArgumentIsKept() {
        let manager = manager(translating: Self.inProgress, to: "{device} se actualiza")
        #expect(manager.frontendFormat(Self.inProgress, "Frontend") == "{device} se actualiza")
    }

    @Test func aTranslationWithAnArgumentTheEnglishLacksGivesWayToTheEnglish() {
        let manager = manager(translating: "ui::common::save", to: "Guardar {dispositivo}")
        #expect(manager.frontendFormat("ui::common::save", "Frontend") == "Save")
    }

    @Test func aStringWithoutEnglishIsKept() {
        let manager = manager(translating: "ui::not_a_key", to: "Guardar {dispositivo}")
        #expect(manager.frontendFormat("ui::not_a_key", "Frontend") == "Guardar {dispositivo}")
    }
}
