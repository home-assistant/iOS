import CarPlay
@testable import HomeAssistant
import Shared
import Testing

@MainActor
struct CarPlayConfirmationTests {
    @Test(arguments: [0, 1, 2, 3])
    func bothChoicesAreThereWhateverTheDisplayAllows(maximumAlertActions: Int) throws {
        var confirmed = 0
        var cancelled = 0
        let template = CarPlayConfirmation.template(
            question: "Unlock the door?",
            confirmStyle: .destructive,
            maximumAlertActions: maximumAlertActions,
            onCancel: { cancelled += 1 },
            onConfirm: { confirmed += 1 }
        )
        #expect((template is CPActionSheetTemplate) == (maximumAlertActions < 2))

        try CarPlayTestRows.run(#require(CarPlayTestRows.action(template, L10n.Alerts.Confirm.cancel)))
        #expect(confirmed == 0)
        #expect(cancelled == 1)
        try CarPlayTestRows.run(#require(CarPlayTestRows.action(template, L10n.Alerts.Confirm.confirm)))
        #expect(confirmed == 1)
        #expect(cancelled == 1)
    }

    /// What is confirmed may present something itself, which CarPlay refuses over another question.
    @Test func whatIsConfirmedRunsOnceTheQuestionIsGone() throws {
        let presenter = FakeCarPlayAlertPresenter()
        var wasGone = false
        CarPlayConfirmation.present(question: "Leave?", on: presenter) {
            wasGone = presenter.presentedTemplate == nil
        }
        CarPlayTestRows.run(CarPlayTestRows.action(presenter.presentedTemplate, L10n.Alerts.Confirm.confirm))
        #expect(wasGone)
    }

    @Test func aConfirmationAfterTheCarIsGoneStillRuns() throws {
        var presenter: FakeCarPlayAlertPresenter? = FakeCarPlayAlertPresenter()
        var confirmed = false
        CarPlayConfirmation.present(question: "Leave?", on: presenter) { confirmed = true }
        let question = try #require(presenter?.presentedTemplate)
        presenter = nil
        CarPlayTestRows.run(CarPlayTestRows.action(question, L10n.Alerts.Confirm.confirm))
        #expect(confirmed)
    }
}
