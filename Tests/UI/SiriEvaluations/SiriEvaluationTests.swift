#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations
import Testing

@Suite(.serialized, .enabled(if: ProcessInfo.processInfo.environment["SIRI_EVALUATIONS"] == "1"))
struct SiriEvaluationTests {
    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "Consent",
        dataset: ConsentScenarios.dataset
    )))
    func consent() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "Entity control",
        dataset: EntityControlScenarios.dataset
    )))
    func entityControl() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
        #expect(result.aggregateValue(.mean(of: .siriResponseAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "Entity control by app",
        dataset: EntityControlByAppScenarios.dataset
    )))
    func entityControlByApp() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
        #expect(result.aggregateValue(.mean(of: .siriResponseAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "Entity state",
        dataset: EntityStateScenarios.dataset
    )))
    func entityState() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
        #expect(result.aggregateValue(.mean(of: .siriResponseAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "App Shortcut phrases",
        dataset: ShortcutPhraseScenarios.dataset
    )))
    func shortcutPhrases() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
        #expect(result.aggregateValue(.mean(of: .siriResponseAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "App tools",
        dataset: AppToolScenarios.dataset
    )))
    func appTools() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "Home tools",
        dataset: HomeToolScenarios.dataset
    )))
    func homeTools() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "To-do lists",
        dataset: ReminderScenarios.dataset
    )))
    func reminders() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "Calendars",
        dataset: CalendarScenarios.dataset
    )))
    func calendars() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsAllPass)) == 1)
    }

    @available(iOS 27.3, *)
    @Test(.evaluates(HomeAssistantSiriEvaluation(
        name: "Phrasing variations",
        dataset: PhrasingVariationScenarios.dataset
    )))
    func phrasingVariations() {
        let result = EvaluationContext.current.result
        #expect(result.aggregateValue(.mean(of: .intentsPercentagePass)) >= 0.7)
    }
}
#endif
