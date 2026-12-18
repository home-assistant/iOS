import Foundation

/// The actions that change a to-do list's items, by their name in the `todo` domain.
public enum TodoService: String, CaseIterable, Sendable {
    case addItem = "add_item"
    case updateItem = "update_item"
    case removeItem = "remove_item"
    case removeCompletedItems = "remove_completed_items"
}
