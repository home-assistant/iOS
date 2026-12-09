import UIKit

/// Reaches the list and menu controls a person uses by swiping, dragging or opening a menu, which a
/// hosted unit test cannot gesture at: SwiftUI `Menu`s, `.contextMenu`s, `.onDelete` and `.onMove`.
extension SwiftUIScreenDriver {
    /// The buttons on screen that open a SwiftUI `Menu`, in view order.
    var menuButtonsInViewOrder: [UIButton] {
        views(of: UIButton.self).filter { $0.menu != nil }
    }

    /// Opens the menu of `button` as a tap would, so SwiftUI builds its content, and returns the
    /// titles of its items (submenus flattened). The menu is closed again before this returns.
    func menuItemTitles(of button: UIButton) async -> [String] {
        var titles: [String] = []
        await withOpenMenu(of: button) { actions in
            titles = actions.map(\.title)
        }
        return titles
    }

    /// Opens the menu of `button`, picks the item titled `title` and closes the menu. Returns whether
    /// the menu had an enabled item with that title.
    @discardableResult
    func chooseMenuItem(_ title: String, in button: UIButton) async -> Bool {
        var chosen = false
        await withOpenMenu(of: button) { actions in
            guard let action = actions.first(where: {
                $0.title == title && !$0.attributes.contains(.disabled)
            }) else {
                print("SwiftUIScreenDriver: no menu item \(title) in \(actions.map(\.title))")
                return
            }
            action.perform(NSSelectorFromString("performWithSender:target:"), with: nil, with: nil)
            chosen = true
        }
        await settle()
        return chosen
    }

    /// The list of the sheet presented on top, for a sheet that brings no navigation stack of its own.
    var presentedList: UICollectionView? {
        presented.flatMap { views(of: UICollectionView.self, in: $0.view).first }
    }

    /// Runs the row's swipe-to-delete action (a list's `.onDelete`). Returns whether the row has one.
    @discardableResult
    func swipeToDelete(_ indexPath: IndexPath) async -> Bool {
        guard let list else { return false }
        let selector = NSSelectorFromString("_trailingSwipeActionsConfigurationForIndexPath:")
        guard list.collectionViewLayout.responds(to: selector),
              let configuration = list.collectionViewLayout.perform(selector, with: indexPath)?
              .takeUnretainedValue() as? UISwipeActionsConfiguration,
              let action = configuration.actions.first(where: { $0.style == .destructive }) else {
            return false
        }
        action.handler(action, list) { _ in }
        await settle()
        return true
    }

    /// Drops the row at `source` onto `destination`, as reordering in edit mode does (a list's `.onMove`).
    func moveRow(from source: IndexPath, to destination: IndexPath) async {
        guard let list else { return }
        list.dataSource?.collectionView?(list, moveItemAt: source, to: destination)
        await settle()
    }

    /// Long-presses the row at `indexPath` of the list on top, picks the item titled `title` from its
    /// context menu (a row's `.contextMenu`) and closes the menu. Returns whether there was one.
    @discardableResult
    func chooseContextMenuItem(_ title: String, at indexPath: IndexPath) async -> Bool {
        guard let list,
              let interaction = list.interactions.compactMap({ $0 as? UIContextMenuInteraction }).first else { return false }
        list.scrollToItem(at: indexPath, at: .centeredVertically, animated: false)
        await settle(1)
        guard let cell = list.cellForItem(at: indexPath) else { return false }
        var chosen = false
        await withOpenMenu(of: interaction, at: CGPoint(x: cell.frame.midX, y: cell.frame.midY)) { actions in
            guard let action = actions.first(where: {
                $0.title == title && !$0.attributes.contains(.disabled)
            }) else {
                print("SwiftUIScreenDriver: no context menu item \(title) in \(actions.map(\.title))")
                return
            }
            action.perform(NSSelectorFromString("performWithSender:target:"), with: nil, with: nil)
            chosen = true
        }
        await settle()
        return chosen
    }

    private func withOpenMenu(of button: UIButton, _ body: ([UIAction]) -> Void) async {
        guard let interaction = button.contextMenuInteraction else { return }
        await withOpenMenu(of: interaction, at: CGPoint(x: button.bounds.midX, y: button.bounds.midY), body)
    }

    private func withOpenMenu(
        of interaction: UIContextMenuInteraction,
        at location: CGPoint,
        _ body: ([UIAction]) -> Void
    ) async {
        let selector = NSSelectorFromString("_presentMenuAtLocation:")
        guard let implementation = interaction.method(for: selector) else { return }
        typealias Present = @convention(c) (AnyObject, Selector, CGPoint) -> Void
        unsafeBitCast(implementation, to: Present.self)(interaction, selector, location)

        var actions: [UIAction] = []
        await waitUntil(timeout: 10) {
            interaction.updateVisibleMenu { menu in
                actions = Self.flatten(menu)
                return menu
            }
            return !actions.isEmpty
        }
        body(actions)
        interaction.dismissMenu()
        // The next menu only opens once this one has finished closing.
        await waitUntil(timeout: 5) {
            (interaction.value(forKey: "_hasVisibleMenu") as? Bool) != true
        }
        await settle()
    }

    private static func flatten(_ menu: UIMenu) -> [UIAction] {
        menu.children.flatMap { element -> [UIAction] in
            if let action = element as? UIAction { return [action] }
            if let submenu = element as? UIMenu { return flatten(submenu) }
            return []
        }
    }
}
