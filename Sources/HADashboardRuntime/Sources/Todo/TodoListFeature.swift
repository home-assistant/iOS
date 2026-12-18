import Foundation

/// What a to-do list lets be done to its items, as its `supported_features` bits say
/// (`TodoListEntityFeature`).
public enum TodoListFeature: Int, CaseIterable, Sendable {
    case createItem = 1
    case deleteItem = 2
    case updateItem = 4
    case moveItem = 8
    case setDueDate = 16
    case setDueDatetime = 32
    case setDescription = 64

    /// Whether a list's features include this one.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
