#if canImport(CarPlay)
import CarPlay
import Foundation
import Shared

final class CarPlayEditItemFlow {
    typealias DisplayItem = (title: String, subtitle: String?, image: UIImage)

    private weak var interfaceController: CarPlayNavigationPresenting?
    private let viewModel: CarPlayAddItemViewModel
    private let itemDisplay: (MagicItem) -> DisplayItem
    private let onFinish: () -> Void

    let template = CPListTemplate(title: L10n.CarPlay.QuickAccess.EditItem.title, sections: [])

    init(
        interfaceController: CarPlayNavigationPresenting?,
        viewModel: CarPlayAddItemViewModel = CarPlayAddItemViewModel(),
        itemDisplay: @escaping (MagicItem) -> DisplayItem,
        onFinish: @escaping () -> Void
    ) {
        self.interfaceController = interfaceController
        self.viewModel = viewModel
        self.itemDisplay = itemDisplay
        self.onFinish = onFinish
    }

    func start() {
        let items = viewModel.editableItems
        guard !items.isEmpty else {
            Current.Log.error("Attempted to start CarPlay edit item flow without any items")
            onFinish()
            return
        }

        guard interfaceController?.pushTemplateWithinDepthLimit(template, animated: true, completion: nil) != false else {
            onFinish()
            return
        }
        render(items: items)
    }

    private func render(items: [MagicItem]) {
        let rows = items.prefix(Int(CPListTemplate.maximumItemCount)).map { item -> CPListItem in
            let display = itemDisplay(item)
            let row = CPListItem(
                text: display.title,
                detailText: display.subtitle,
                image: display.image
            )
            row.handler = { [weak self] _, completion in
                self?.presentConfirmation(item: item, title: display.title)
                completion()
            }
            return row
        }

        template.updateSections([CPListSection(items: Array(rows))])
    }

    private func presentConfirmation(item: MagicItem, title: String) {
        let deleteAction = CPAlertAction(
            title: L10n.delete,
            style: .destructive
        ) { [weak self] _ in
            self?.delete(item: item)
        }
        let requireConfirmationAction = CPAlertAction(
            title: L10n.CarPlay.QuickAccess.AddItem.Confirmation.require,
            style: .default
        ) { [weak self] _ in
            self?.updateConfirmation(item: item, requiresConfirmation: true)
        }
        let noConfirmationAction = CPAlertAction(
            title: L10n.CarPlay.QuickAccess.EditItem.Confirmation.noConfirmation,
            style: .default
        ) { [weak self] _ in
            self?.updateConfirmation(item: item, requiresConfirmation: false)
        }
        let cancelAction = CPAlertAction(
            title: L10n.Alerts.Confirm.cancel,
            style: .cancel
        ) { [weak self] _ in
            self?.interfaceController?.dismissTemplate(animated: true, completion: CarPlayCompletion.logFailure)
        }

        let actions: [CPAlertAction] = supportsRunConfirmation(item)
            ? [deleteAction, requireConfirmationAction, noConfirmationAction, cancelAction]
            : [deleteAction, cancelAction]

        let actionSheet = CPActionSheetTemplate(
            title: title,
            message: nil,
            actions: actions
        )
        interfaceController?.presentTemplate(actionSheet, animated: true, completion: CarPlayCompletion.logFailure)
    }

    /// Whether the per-item "require confirmation" setting has any effect when tapping this item.
    /// Folders, areas and assist items don't execute a guarded action, control-screen domains (climate)
    /// open their own screen, and built-in-confirmation domains (lock) always confirm — so the
    /// require-confirmation question doesn't apply to any of them.
    private func supportsRunConfirmation(_ item: MagicItem) -> Bool {
        switch item.type {
        case .folder, .area, .assistPipeline, .assistPrompt, .complication:
            return false
        case .entity:
            guard let domain = item.domain else { return true }
            return !domain.hasControlScreen && !domain.hasBuiltInConfirmation
        case .script, .scene, .unsupported:
            return true
        }
    }

    private func delete(item: MagicItem) {
        viewModel.deleteItemFromQuickAccess(item)
        finish()
    }

    private func updateConfirmation(item: MagicItem, requiresConfirmation: Bool) {
        viewModel.updateItemConfirmation(item, requiresConfirmation: requiresConfirmation)
        finish()
    }

    /// The flow is only released once the edit list is gone: if the pop fails, the list stays on screen
    /// and its handlers still need the flow behind them.
    private func finish() {
        interfaceController?.dismissTemplate(animated: true) { [weak self] _, error in
            if let error {
                Current.Log.error("CarPlay edit item flow failed to dismiss its action sheet: \(error)")
            }
            self?.interfaceController?.popToRootTemplate(animated: true) { [weak self] _, error in
                if let error {
                    Current.Log.error("CarPlay edit item flow failed to pop to the root: \(error)")
                    return
                }
                self?.onFinish()
            }
        }
    }
}
#endif
