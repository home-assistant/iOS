import Foundation

/// The actions the to-do page sends to change a list's items, as the frontend sends them
/// (`data/todo.ts`).
public enum TodoActions {
    private static func call(
        _ service: TodoService,
        entityId: String,
        data: [String: HADashboardValue]
    ) -> HADashboardServiceCall {
        HADashboardServiceCall(
            domain: "todo",
            service: service.rawValue,
            target: ["entity_id": .string(entityId)],
            data: data.isEmpty ? nil : .object(data)
        )
    }

    /// `createItem`: a new item to do, with what else it was given.
    public static func add(
        summary: String,
        description: String? = nil,
        due: TodoItemDue? = nil,
        entityId: String,
        calendar: Calendar
    ) -> HADashboardServiceCall {
        var data: [String: HADashboardValue] = ["item": .string(summary)]
        if let description, !description.isEmpty {
            data["description"] = .string(description)
        }
        if let due {
            let (key, value) = due.serviceData(calendar: calendar)
            data[key] = .string(value)
        }
        return call(.addItem, entityId: entityId, data: data)
    }

    /// Ticks an item off, or back on.
    public static func setCompleted(_ isCompleted: Bool, uid: String, entityId: String) -> HADashboardServiceCall {
        call(.updateItem, entityId: entityId, data: [
            "item": .string(uid),
            "status": .string(isCompleted ? TodoItemStatus.completed.rawValue : TodoItemStatus.needsAction.rawValue),
        ])
    }

    /// `updateItem`: what the editor changed. A cleared description or due date is sent as
    /// nothing where the list can hold one.
    public static func update(
        uid: String,
        summary: String,
        description: String?,
        due: TodoItemDue?,
        features: Int,
        entityId: String,
        calendar: Calendar
    ) -> HADashboardServiceCall {
        var data: [String: HADashboardValue] = ["item": .string(uid), "rename": .string(summary)]
        if TodoListFeature.setDescription.isSupported(by: features) {
            data["description"] = description.flatMap { $0.isEmpty ? nil : .string($0) } ?? .null
        }
        if let due {
            let (key, value) = due.serviceData(calendar: calendar)
            data[key] = .string(value)
        } else if TodoListFeature.setDueDatetime.isSupported(by: features) {
            data["due_datetime"] = .null
        } else if TodoListFeature.setDueDate.isSupported(by: features) {
            data["due_date"] = .null
        }
        return call(.updateItem, entityId: entityId, data: data)
    }

    public static func remove(uids: [String], entityId: String) -> HADashboardServiceCall {
        call(.removeItem, entityId: entityId, data: ["item": .array(uids.map(HADashboardValue.string))])
    }

    /// The "Clear items" of the completed ones.
    public static func removeCompleted(entityId: String) -> HADashboardServiceCall {
        call(.removeCompletedItems, entityId: entityId, data: [:])
    }
}
