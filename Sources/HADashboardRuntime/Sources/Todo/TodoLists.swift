import Foundation
import HAKit

/// The to-do lists of the to-do page (`getTodoLists`): every `todo` entity that is not
/// unavailable nor hidden, by name.
public enum TodoLists {
    public static func lists(
        entities: some Sequence<HAEntity>,
        presenter: DashboardEntityPresenter
    ) -> [(entityId: String, name: String)] {
        entities
            .filter { entity in
                Domain(entityId: entity.entityId) == .todo
                    && entity.state != Domain.State.unavailable.rawValue
                    && presenter.hass.entities[entity.entityId]?.isHidden != true
            }
            .map { (entityId: $0.entityId, name: presenter.name(entityId: $0.entityId, entity: $0)) }
            .sorted { lhs, rhs in
                switch lhs.name.localizedCaseInsensitiveCompare(rhs.name) {
                case .orderedAscending: true
                case .orderedDescending: false
                case .orderedSame: lhs.entityId < rhs.entityId
                }
            }
    }

    /// The list the page opens on: the one asked for, else the one last shown, else the first.
    public static func initialList(
        asked: String?,
        remembered: String?,
        lists: [(entityId: String, name: String)]
    ) -> String? {
        let ids = lists.map(\.entityId)
        if let asked, ids.contains(asked) {
            return asked
        }
        if let remembered, ids.contains(remembered) {
            return remembered
        }
        return ids.first
    }

    /// What a list's `supported_features` say it allows.
    public static func features(of entity: HAEntity?) -> Int {
        (entity?.attributes.dictionary["supported_features"] as? NSNumber)?.intValue ?? 0
    }

    /// The items still to do, in the list's order, then the done ones (`hui-todo-list-card`).
    public static func split(_ items: [TodoItem]) -> (active: [TodoItem], completed: [TodoItem]) {
        (items.filter { !$0.status.isCompleted }, items.filter(\.status.isCompleted))
    }
}
