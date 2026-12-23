import CarPlay
@testable import HomeAssistant
import Shared
import Testing

@MainActor
struct CarPlayConfirmationTests {
    @Test(arguments: [0, 1, 2, 3])
    func bothChoicesAreThereWhateverTheDisplayAllows(maximumAlertActions: Int) throws {
        var confirmed = 0
        var dismissed = 0
        let template = CarPlayConfirmation.template(
            question: "Unlock the door?",
            confirmStyle: .destructive,
            maximumAlertActions: maximumAlertActions,
            onConfirm: { confirmed += 1 },
            dismiss: { dismissed += 1 }
        )
        #expect((template is CPActionSheetTemplate) == (maximumAlertActions < 2))

        try CarPlayTestRows.run(#require(CarPlayTestRows.action(template, L10n.Alerts.Confirm.cancel)))
        #expect(confirmed == 0)
        #expect(dismissed == 1)
        try CarPlayTestRows.run(#require(CarPlayTestRows.action(template, L10n.Alerts.Confirm.confirm)))
        #expect(confirmed == 1)
        #expect(dismissed == 2)
    }
}
