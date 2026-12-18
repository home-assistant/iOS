import Foundation

/// Whether a to-do item is done (`TodoItemStatus`).
public enum TodoItemStatus: String, CaseIterable, Sendable {
    case needsAction = "needs_action"
    case completed
    /// One the server added after this was written: shown with the items still to do.
    case unknown

    public init(value: String?) {
        self = value.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    public var isCompleted: Bool {
        self == .completed
    }
}
