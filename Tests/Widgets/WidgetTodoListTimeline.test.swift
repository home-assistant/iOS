@testable import HomeAssistant

import Foundation
import GRDB
import HAKit
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UserNotifications
import WidgetKit

/// The to-do list widget: which list its timeline shows, the items it keeps, how each item's due
/// date reads, and the view drawing every state.
///
/// `.isolatedEnvironment`: servers, the API cache and the database are installed per test and the
/// stub connection answers on the test's own task; the one PromiseKit hop only resumes the await.
@Suite(.isolatedEnvironment)
struct WidgetTodoListTimelineTests {
    @available(iOS 17, *)
    private var provider: WidgetTodoListAppIntentTimelineProvider { .init() }

    private struct TimelineContext: WidgetTimelineContext {
        var family: WidgetFamily = .systemMedium
        var isPreview = false
    }

    // MARK: - Timeline

    @available(iOS 17, *)
    @Test func anUnconfiguredListDoesNotReportALoadFailure() async throws {
        _ = try install(entities: []) { _ in .failure(widgetStubUnexpected) }
        let timeline = await provider.timeline(for: .init(), in: TimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(entry.listId.isEmpty)
        #expect(entry.items.isEmpty)
        #expect(!entry.loadFailed)
        #expect(WidgetTodoListView(entry: entry).isEmpty)
    }

    @available(iOS 17, *)
    @Test func aGalleryPreviewDoesNotFetchRealItems() async throws {
        let (_, connection) = try install(entities: []) { _ in .failure(widgetStubUnexpected) }
        let timeline = await provider.timeline(for: .init(), in: TimelineContext(isPreview: true))
        let entry = try #require(timeline.entries.first)
        #expect(entry.listId == "todo.preview")
        #expect(entry.items.count == 3)
        #expect(!entry.loadFailed)
        #expect(connection.sent.isEmpty)
    }

    @available(iOS 17, *)
    @Test func aFailedRefreshIsNotAnEmptyCompletedList() async throws {
        let (server, _) = try install(entities: []) { _ in .failure(widgetStubUnexpected) }
        let configuration = WidgetTodoListAppIntent()
        configuration.list = .init(
            id: "list",
            entityId: "todo.shopping",
            serverId: server.identifier.rawValue,
            displayString: "Shopping",
            iconName: "checklist"
        )
        let failed = await provider.timeline(for: configuration, in: TimelineContext())
        #expect(failed.entries.first?.loadFailed == true)
        let failedView = try WidgetTodoListView(entry: #require(failed.entries.first))
        #expect(failedView.loadFailed)
        #expect(!failedView.isEmpty)
        #expect(failedView.listId == "todo.shopping")

        Current.api(for: server)?.connection = WidgetStubConnection { _ in
            .success(HAData(value: [
                "changed_states": [String](),
                "service_response": ["todo.shopping": ["items": [[String: String]]()]],
            ]))
        }
        let empty = await provider.timeline(for: configuration, in: TimelineContext())
        #expect(empty.entries.first?.loadFailed == false)
        #expect(empty.entries.first?.items.isEmpty == true)

        Current.servers = FakeServerManager()
        let missing = await provider.timeline(for: configuration, in: TimelineContext())
        #expect(missing.entries.first?.loadFailed == true)
    }

    /// The timeline's only entry is dated now, so asking for a reload at its end would have WidgetKit
    /// reload the widget nonstop, whether or not the list could be loaded.
    @available(iOS 17, *)
    @Test func everyTimelineWaitsBeforeReloading() async throws {
        let now = Date(timeIntervalSince1970: 1_000_000)
        Current.date = { now }
        let expected = TimelineReloadPolicy.after(now.addingTimeInterval(15 * 60))

        _ = try install(entities: []) { _ in .failure(widgetStubUnexpected) }
        let unconfigured = await provider.timeline(for: .init(), in: TimelineContext())
        #expect(unconfigured.policy == expected)

        let (server, _) = try install(entities: [("todo-server", "todo.chores", "Chores")]) { _ in
            .failure(widgetStubUnexpected)
        }
        let failed = await provider.timeline(for: .init(), in: TimelineContext())
        #expect(failed.entries.first?.loadFailed == true)
        #expect(failed.policy == expected)

        Current.api(for: server)?.connection = WidgetStubConnection { _ in
            .success(HAData(value: [
                "changed_states": [String](),
                "service_response": ["todo.chores": ["items": [[String: String]]()]],
            ]))
        }
        let loaded = await provider.timeline(for: .init(), in: TimelineContext())
        #expect(loaded.entries.first?.loadFailed == false)
        #expect(loaded.policy == expected)

        let configuration = WidgetTodoListAppIntent()
        configuration.list = .init(
            id: "list",
            entityId: "todo.chores",
            serverId: server.identifier.rawValue,
            displayString: "Chores",
            iconName: "checklist"
        )
        Current.servers = FakeServerManager()
        let withoutServer = await provider.timeline(for: configuration, in: TimelineContext())
        #expect(withoutServer.entries.first?.loadFailed == true)
        #expect(withoutServer.policy == expected)
    }

    /// The snapshot is an empty list outside the gallery and the mocked list inside it.
    @available(iOS 17, *)
    @Test func theSnapshotIsOnlyFilledInTheGallery() async throws {
        let (_, connection) = try install(entities: [("todo-server", "todo.chores", "Chores")]) { _ in
            .failure(widgetStubUnexpected)
        }
        let live = await provider.snapshot(for: .init(), in: TimelineContext(family: .systemLarge))
        #expect(live.listId.isEmpty)
        #expect(live.items.isEmpty)
        #expect(live.family == .systemLarge)

        let gallery = await provider.snapshot(for: .init(), in: TimelineContext(isPreview: true))
        #expect(gallery.listId == "todo.preview")
        #expect(gallery.items.map(\.summary) == ["Milk", "Bread", "Eggs"])
        #expect(connection.sent.isEmpty)
    }

    /// A widget with a server but no list shows that server's first list, keeping only the items
    /// still to do.
    @available(iOS 17, *)
    @Test func withoutAListTheServersFirstListIsShown() async throws {
        let (server, connection) = try install(entities: [
            ("other", "todo.misc", "Misc"),
            ("todo-server", "todo.chores", "Chores"),
        ]) { _ in
            .success(HAData(value: [
                "changed_states": [String](),
                "service_response": ["todo.chores": ["items": [
                    ["summary": "Sweep", "uid": "1", "status": "needs_action"],
                    ["summary": "Dishes", "uid": "2", "status": "completed"],
                ]]],
            ]))
        }
        let configuration = WidgetTodoListAppIntent()
        configuration.server = IntentServerAppEntity(from: server)

        let timeline = await provider.timeline(for: configuration, in: TimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(entry.serverId == "todo-server")
        #expect(entry.listId == "todo.chores")
        #expect(entry.listTitle == "Chores")
        #expect(entry.items.map(\.summary) == ["Sweep"])
        #expect(!entry.loadFailed)
        #expect(connection.sent.first?.data["entity_id"] as? String == "todo.chores")
    }

    /// Without a server or a list, any server's list is better than an empty widget.
    @available(iOS 17, *)
    @Test func withoutAServerAnyListIsShown() async throws {
        _ = try install(entities: [("other", "todo.misc", "Misc")]) { _ in .failure(widgetStubUnexpected) }
        let configuration = WidgetTodoListAppIntent()
        configuration.server = IntentServerAppEntity(identifier: .init(rawValue: "todo-server"))

        let timeline = await provider.timeline(for: configuration, in: TimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(entry.serverId == "other")
        #expect(entry.listId == "todo.misc")
        #expect(entry.loadFailed)
        let value = try await WidgetTodoListAppIntent().perform().value
        #expect(value == true)
    }

    // MARK: - Completing an item

    @available(iOS 17, *)
    @Test func completingAnItemSendsTheService() async throws {
        let (server, connection) = try install(entities: []) { _ in .success(.empty) }
        let notifications = RecordingDispatcher()
        Current.notificationDispatcher = notifications
        let intent = TodoItemCompleteAppIntent(
            serverId: server.identifier.rawValue,
            listId: "todo.shopping",
            itemId: "uid-1"
        )
        intent.hapticConfirmation = false
        _ = try await intent.perform()
        #expect(connection.sentCommands == ["services/todo/update_item"])
        #expect(connection.sent.first?.data["status"] as? String == "completed")
        #expect(notifications.ids.isEmpty)

        let failing = WidgetStubConnection { _ in .failure(widgetStubUnexpected) }
        Current.api(for: server)?.connection = failing
        _ = try await intent.perform()
        #expect(failing.sent.count == 1)
        #expect(notifications.ids == [.intentPerformActionFailed])

        let unknown = TodoItemCompleteAppIntent()
        _ = try await unknown.perform()
        #expect(unknown.serverId.isEmpty)
    }

    @available(iOS 17, *)
    @Test func theListPickerNeedsAServerFirst() async throws {
        _ = try install(entities: [("todo-server", "todo.chores", "Chores")]) { _ in .failure(widgetStubUnexpected) }
        let query = TodoListAppEntityQuery()
        let byId = try await query.entities(for: ["todo-server-todo.chores"])
        let suggested = try await query.suggestedEntities()
        let matching = try await query.entities(matching: "Ch")
        #expect(byId.isEmpty)
        #expect(suggested.sections.flatMap(\.items).isEmpty)
        #expect(matching.sections.flatMap(\.items).isEmpty)

        let entity = TodoListAppEntity(
            id: "1",
            entityId: "todo.chores",
            serverId: "todo-server",
            displayString: "Chores",
            iconName: "checklist"
        )
        #expect(!String(describing: entity.displayRepresentation.title).isEmpty)
    }

    /// Once a server is picked, its lists are offered, searchable by name.
    @available(iOS 17, *)
    @Test func thePickedServersListsAreOffered() throws {
        _ = try install(entities: [
            ("todo-server", "todo.chores", "Chores"),
            ("todo-server", "todo.shopping", "Shopping"),
            ("other", "todo.misc", "Misc"),
        ]) { _ in .failure(widgetStubUnexpected) }

        let lists = TodoListAppEntityQuery.todoListEntities(serverId: "todo-server")
        #expect(Set(lists.map(\.entityId)) == ["todo.chores", "todo.shopping"])
        #expect(lists.allSatisfy { $0.serverId == "todo-server" && $0.iconName == "checklist.checked" })
        let chores = try #require(lists.first { $0.entityId == "todo.chores" })
        #expect(chores.id == "todo-server-todo.chores")
        #expect(chores.displayString == "Chores")

        let matching = TodoListAppEntityQuery.todoListEntities(serverId: "todo-server", matching: "Shop")
        #expect(matching.map(\.entityId) == ["todo.shopping"])
        #expect(TodoListAppEntityQuery.todoListEntities(serverId: nil).isEmpty)
    }

    // MARK: - Due dates

    @available(iOS 17, *)
    @Test func dueDatesReadRelativeToNow() throws {
        let view = Self.view(items: [])
        let now = Date()
        #expect(view.dueDisplay(for: Self.item(due: nil, raw: nil)) == nil)

        let soon = try #require(view.dueDisplay(for: Self.item(due: now.addingTimeInterval(20), raw: "T")))
        #expect(soon.text == L10n.Widgets.TodoList.DueDate.now)

        let inMinutes = try #require(view.dueDisplay(for: Self.item(due: now.addingTimeInterval(10 * 60), raw: "T")))
        #expect(!inMinutes.isPastDateOnly)
        #expect(!inMinutes.text.isEmpty)

        let minutesAgo = try #require(view.dueDisplay(for: Self.item(due: now.addingTimeInterval(-10 * 60), raw: "T")))
        #expect(!minutesAgo.isPastDateOnly)
        #expect(minutesAgo.text != inMinutes.text)

        let inHours = try #require(view.dueDisplay(for: Self.item(due: now.addingTimeInterval(5 * 3600), raw: "T")))
        #expect(!inHours.isPastDateOnly)

        let today = try #require(view.dueDisplay(for: Self.item(due: now, raw: "2026-01-01")))
        #expect(today.text == L10n.Widgets.TodoList.DueDate.today)

        let yesterday = try #require(view.dueDisplay(for: Self.item(
            due: now.addingTimeInterval(-3 * 24 * 3600),
            raw: "2026-01-01"
        )))
        #expect(yesterday.isPastDateOnly)

        let nextWeek = try #require(view.dueDisplay(for: Self.item(
            due: now.addingTimeInterval(6 * 24 * 3600),
            raw: "2026-01-01"
        )))
        #expect(!nextWeek.isPastDateOnly)
    }

    // MARK: - Rendering

    @available(iOS 17, *)
    @Test @MainActor func theViewDrawsEveryState() {
        let now = Date()
        render(Self.view(items: [
            Self.item(due: nil, raw: nil),
            Self.item(due: now.addingTimeInterval(3600 * 30), raw: "2026-01-01"),
            Self.item(due: now.addingTimeInterval(-3600 * 30), raw: "2026-01-01"),
            Self.item(due: now.addingTimeInterval(600), raw: "T"),
        ]))
        render(Self.view(items: []))
        render(WidgetTodoListView(serverId: "", listId: "", title: "", items: [], isEmpty: true))
    }

    // MARK: - Helpers

    private final class RecordingDispatcher: LocalNotificationDispatcherProtocol, @unchecked Sendable {
        private let lock = NSLock()
        private var sent: [NotificationIdentifier] = []

        var ids: [NotificationIdentifier] {
            lock.lock()
            defer { lock.unlock() }
            return sent
        }

        func send(_ notification: LocalNotificationDispatcher.Notification) {
            lock.lock()
            sent.append(notification.id)
            lock.unlock()
        }

        func reschedule(_ content: UNNotificationContent, after delay: TimeInterval) {}
    }

    /// Registers one server whose API answers through `respond`, with `entities` (server id,
    /// entity id, name) stored as to-do lists in a fresh in-memory database.
    private func install(
        entities: [(String, String, String)],
        _ respond: @escaping WidgetStubConnection.Responder
    ) throws -> (Server, WidgetStubConnection) {
        let database = try SettingsTestDatabase.make()
        try database.write { db in
            for (serverId, entityId, name) in entities {
                try HAAppEntity(
                    id: "\(serverId)-\(entityId)",
                    entityId: entityId,
                    serverId: serverId,
                    domain: "todo",
                    name: name,
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
        }
        Current.database = { database }
        let servers = FakeServerManager()
        _ = servers.add(identifier: .init(rawValue: "other"), serverInfo: .fake())
        let server = servers.add(identifier: .init(rawValue: "todo-server"), serverInfo: .fake())
        Current.servers = servers
        let connection = WidgetStubConnection(respond: respond)
        for each in servers.all {
            let api = HomeAssistantAPI(server: each)
            api.connection = each == server ? connection : WidgetStubConnection { _ in .failure(widgetStubUnexpected) }
            Current.setCachedApi(api, for: each.identifier)
        }
        return (server, connection)
    }

    @available(iOS 17, *)
    private static func view(items: [TodoListItem]) -> WidgetTodoListView {
        WidgetTodoListView(serverId: "server", listId: "todo.list", title: "Groceries", items: items, isEmpty: false)
    }

    private static func item(due: Date?, raw: String?) -> TodoListItem {
        TodoListItem(
            summary: "Item",
            uid: UUID().uuidString,
            status: "needs_action",
            description: nil,
            dueRaw: raw,
            due: due
        )
    }

    @MainActor
    private func render(_ view: some View) {
        let controller = UIHostingController(rootView: view)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 360, height: 380))
        window.rootViewController = controller
        window.isHidden = false
        controller.view.setNeedsLayout()
        controller.view.layoutIfNeeded()
        window.isHidden = true
        window.rootViewController = nil
    }
}
