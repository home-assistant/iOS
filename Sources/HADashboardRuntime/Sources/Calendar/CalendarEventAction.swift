import Foundation

/// A change to a calendar's events, as the calendar page sends it (`calendar/event/create`,
/// `update`, `delete`): which kind, and the message's fields beside its type.
public enum CalendarEventAction: Equatable, Sendable {
    case create(entityId: String, event: HADashboardValue)
    case update(
        entityId: String,
        uid: String,
        recurrenceId: String?,
        range: CalendarRecurrenceRange?,
        event: HADashboardValue
    )
    case delete(entityId: String, uid: String, recurrenceId: String?, range: CalendarRecurrenceRange?)

    /// The fields of the message.
    public var data: HADashboardValue {
        switch self {
        case let .create(entityId, event):
            return ["entity_id": .string(entityId), "event": event]
        case let .update(entityId, uid, recurrenceId, range, event):
            var data: [String: HADashboardValue] = ["entity_id": .string(entityId), "uid": .string(uid), "event": event]
            Self.add(recurrenceId: recurrenceId, range: range, to: &data)
            return .object(data)
        case let .delete(entityId, uid, recurrenceId, range):
            var data: [String: HADashboardValue] = ["entity_id": .string(entityId), "uid": .string(uid)]
            Self.add(recurrenceId: recurrenceId, range: range, to: &data)
            return .object(data)
        }
    }

    private static func add(
        recurrenceId: String?,
        range: CalendarRecurrenceRange?,
        to data: inout [String: HADashboardValue]
    ) {
        if let recurrenceId {
            data["recurrence_id"] = .string(recurrenceId)
        }
        if let range {
            data["recurrence_range"] = .string(range.rawValue)
        }
    }
}
