import Foundation

/// An item of a to-do list (`TodoItem` of `todo/item/subscribe`).
public struct TodoItem: Identifiable, Equatable, Sendable {
    public var id: String {
        uid
    }

    public let uid: String
    public let summary: String
    public let status: TodoItemStatus
    public let due: TodoItemDue?
    public let description: String?

    public init(
        uid: String,
        summary: String,
        status: TodoItemStatus = .needsAction,
        due: TodoItemDue? = nil,
        description: String? = nil
    ) {
        self.uid = uid
        self.summary = summary
        self.status = status
        self.due = due
        self.description = description
    }

    /// Reads one item as the server sends it.
    public init?(value: HADashboardValue) {
        guard let uid = value["uid"]?.stringValue else {
            return nil
        }
        self.init(
            uid: uid,
            summary: value["summary"]?.stringValue ?? "",
            status: TodoItemStatus(value: value["status"]?.stringValue),
            due: TodoItemDue(value: value["due"]?.stringValue),
            description: value["description"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        )
    }

    /// Whether it is past its deadline and not done.
    public func isOverdue(now: Date, calendar: Calendar) -> Bool {
        guard !status.isCompleted, let deadline = due?.deadline(calendar: calendar) else {
            return false
        }
        return deadline < now
    }
}
