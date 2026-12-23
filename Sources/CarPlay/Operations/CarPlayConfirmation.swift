import CarPlay
import Shared

/// Asks the driver before something runs, always with a way to say no.
enum CarPlayConfirmation {
    private static let choiceCount = 2

    static func present(
        question: String,
        confirmStyle: CPAlertAction.Style = .default,
        on presenter: CarPlayAlertPresenting?,
        onConfirm: @escaping () -> Void
    ) {
        let dismiss = { [weak presenter] in
            guard let presenter else { return }
            presenter.dismissTemplate(animated: true, completion: CarPlayCompletion.logFailure)
        }
        presenter?.presentTemplate(
            template(question: question, confirmStyle: confirmStyle, onConfirm: onConfirm, dismiss: dismiss),
            animated: true,
            completion: CarPlayCompletion.logFailure
        )
    }

    /// An alert where it has room for both choices, else an action sheet.
    ///
    /// An alert silently drops the first buttons over its maximum, which depends on the display: on a
    /// HomeView only the one that confirms was left. An action sheet has no maximum. The choice to
    /// cancel is not in the cancel style, for a display that draws no button for it.
    static func template(
        question: String,
        confirmStyle: CPAlertAction.Style,
        maximumAlertActions: Int = Int(CPAlertTemplate.maximumActionCount),
        onConfirm: @escaping () -> Void,
        dismiss: @escaping () -> Void
    ) -> CPTemplate {
        let cancel = CPAlertAction(title: L10n.Alerts.Confirm.cancel, style: .default) { _ in
            dismiss()
        }
        let confirm = CPAlertAction(title: L10n.Alerts.Confirm.confirm, style: confirmStyle) { _ in
            onConfirm()
            dismiss()
        }
        guard maximumAlertActions >= choiceCount else {
            return CPActionSheetTemplate(title: question, message: nil, actions: [confirm, cancel])
        }
        return CPAlertTemplate(titleVariants: [question], actions: [cancel, confirm])
    }
}
