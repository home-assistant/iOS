import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The to-do page's lists, items and the actions it sends.
@MainActor
struct TodoTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam") ?? .current
        return calendar
    }

    @Test func anItemIsReadAsTheServerSendsIt() {
        let item = TodoItem(value: [
            "uid": "1",
            "summary": "Milk",
            "status": "needs_action",
            "due": "2026-12-18",
            "description": "",
        ])
        #expect(item == TodoItem(uid: "1", summary: "Milk", due: .date(DateComponents(year: 2026, month: 12, day: 18))))
        #expect(TodoItem(value: ["uid": "2", "summary": "Bread", "status": "archived"])?.status == .unknown)
        #expect(
            TodoItemDue(value: "2026-12-18T09:00:00+01:00") ==
                .dateTime(Date(timeIntervalSince1970: 1_797_580_800))
        )
    }

    @Test func aDayIsDueByItsEndAndOnlyAnUndoneItemIsOverdue() {
        let due = TodoItemDue.date(DateComponents(year: 2026, month: 12, day: 18))
        let lateEvening = Date(timeIntervalSince1970: 1_797_634_800) // 2026-12-18 23:00 in Amsterdam.
        let nextMorning = Date(timeIntervalSince1970: 1_797_667_200) // 2026-12-19 08:00.

        #expect(!TodoItem(uid: "1", summary: "Milk", due: due).isOverdue(now: lateEvening, calendar: calendar))
        #expect(TodoItem(uid: "1", summary: "Milk", due: due).isOverdue(now: nextMorning, calendar: calendar))
        #expect(
            !TodoItem(uid: "1", summary: "Milk", status: .completed, due: due)
                .isOverdue(now: nextMorning, calendar: calendar)
        )
    }

    @Test func theListsAreTheAvailableAndShownOnesByName() throws {
        let presenter = DashboardEntityPresenter(
            hass: HomeAssistantSnapshot(entities: [DashboardEntityRegistryEntry(
                entityId: "todo.hidden",
                isHidden: true
            )]),
            strings: DashboardStrings(),
            describer: DashboardEntityDescriber()
        )
        let entities = try [
            #require(Fixtures.entity("todo.work", "2", ["friendly_name": "Work"])),
            #require(Fixtures.entity("todo.groceries", "0", ["friendly_name": "Groceries"])),
            #require(Fixtures.entity("todo.broken", "unavailable", ["friendly_name": "Broken"])),
            #require(Fixtures.entity("todo.hidden", "0", ["friendly_name": "Hidden"])),
            #require(Fixtures.entity("light.kitchen", "on")),
        ]
        let lists = TodoLists.lists(entities: entities, presenter: presenter)

        #expect(lists.map(\.entityId) == ["todo.groceries", "todo.work"])
        #expect(TodoLists.initialList(asked: "todo.work", remembered: "todo.groceries", lists: lists) == "todo.work")
        #expect(TodoLists.initialList(asked: "todo.gone", remembered: "todo.work", lists: lists) == "todo.work")
        #expect(TodoLists.initialList(asked: nil, remembered: nil, lists: lists) == "todo.groceries")
    }

    @Test func theActionsAreSentAsTheFrontendSendsThem() {
        let due = TodoItemDue.date(DateComponents(year: 2026, month: 12, day: 18))
        #expect(
            TodoActions
                .add(summary: "Milk", due: due, entityId: "todo.a", calendar: calendar) == HADashboardServiceCall(
                    domain: "todo",
                    service: "add_item",
                    target: ["entity_id": "todo.a"],
                    data: ["item": "Milk", "due_date": "2026-12-18"]
                )
        )
        #expect(TodoActions.setCompleted(true, uid: "1", entityId: "todo.a").data == [
            "item": "1",
            "status": "completed",
        ])
        // A cleared due date is sent as nothing, in the form the list keeps.
        let cleared = TodoActions.update(
            uid: "1",
            summary: "Milk",
            description: "",
            due: nil,
            features: TodoListFeature.setDueDate.rawValue | TodoListFeature.setDescription.rawValue,
            entityId: "todo.a",
            calendar: calendar
        )
        #expect(cleared.data == .object([
            "item": .string("1"),
            "rename": .string("Milk"),
            "description": .null,
            "due_date": .null,
        ]))
        #expect(TodoService.allCases.map(\.rawValue) == [
            "add_item", "update_item", "remove_item", "remove_completed_items",
        ])
    }
}
