import AppIntents
import GRDB
import Shared
import WidgetKit

struct WidgetTodoListEntry: TimelineEntry {
    let date: Date
    let serverId: String
    let listId: String
    let listTitle: String
    let items: [TodoListItem]
    let family: WidgetFamily
    var loadFailed = false
}

@available(iOS 17, macOS 14, *)
struct WidgetTodoListAppIntentTimelineProvider: AppIntentTimelineProvider {
    typealias Entry = WidgetTodoListEntry
    typealias Intent = WidgetTodoListAppIntent

    private static let expiration: Measurement<UnitDuration> = .init(value: 15, unit: .minutes)

    /// Each timeline holds a single entry dated now, so `.atEnd` would mean it has already ended:
    /// WidgetKit would ask for the next one right away, over and over, as often as its budget allows.
    private static var reloadPolicy: TimelineReloadPolicy {
        .after(Current.date().addingTimeInterval(expiration.converted(to: .seconds).value))
    }

    private struct SelectedList {
        let serverId: String
        let entityId: String
        let displayString: String
    }

    private func selectedList(for configuration: Intent) -> SelectedList? {
        if let list = configuration.list {
            return SelectedList(
                serverId: list.serverId,
                entityId: list.entityId,
                displayString: list.displayString
            )
        }

        let preferredServerId = configuration.server?.id
        let entities = ControlEntityProvider(domains: [.todo]).getEntities()

        if let preferredServerId {
            for (server, values) in entities where server.identifier.rawValue == preferredServerId {
                if let entity = values.first {
                    return SelectedList(
                        serverId: entity.serverId,
                        entityId: entity.entityId,
                        displayString: entity.name
                    )
                }
            }
        }

        for (_, values) in entities {
            if let entity = values.first {
                return SelectedList(
                    serverId: entity.serverId,
                    entityId: entity.entityId,
                    displayString: entity.name
                )
            }
        }

        return nil
    }

    func snapshot(
        for configuration: WidgetTodoListAppIntent,
        in context: some WidgetTimelineContext
    ) async -> WidgetTodoListEntry {
        // `context.isPreview` is WidgetKit's hook for the gallery. The mocked list below shows what
        // the widget looks like in use, without asking a server for anyone's real to-dos.
        guard context.isPreview else {
            return .init(
                date: Date(),
                serverId: "",
                listId: "",
                listTitle: "",
                items: [],
                family: context.family
            )
        }
        return placeholder(in: context)
    }

    func timeline(for configuration: Intent, in context: some WidgetTimelineContext) async -> Timeline<Entry> {
        if context.isPreview {
            return Timeline(entries: [placeholder(in: context)], policy: .never)
        }
        let family = context.family
        guard let selectedList = selectedList(for: configuration) else {
            return Timeline(
                entries: [.init(
                    date: Date(),
                    serverId: "",
                    listId: "",
                    listTitle: "",
                    items: [],
                    family: family
                )],
                policy: Self.reloadPolicy
            )
        }

        guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == selectedList.serverId }),
              let api = Current.api(for: server) else {
            Current.Log.error("No server available for todo list widget")
            return Timeline(
                entries: [.init(
                    date: Date(),
                    serverId: selectedList.serverId,
                    listId: selectedList.entityId,
                    listTitle: selectedList.displayString,
                    items: [],
                    family: family,
                    loadFailed: true
                )],
                policy: Self.reloadPolicy
            )
        }

        do {
            let response = try await api.connection.send(.getItemFromTodoList(listId: selectedList.entityId))
                .promise.asyncValue(timeout: 10)
            let rawItems = response.serviceResponse.first?.value.items ?? []

            // Filter only items that need action and limit based on widget size
            let activeItems = rawItems
                .filter { $0.status == "needs_action" }
                .prefix(WidgetFamilySizes.todoListSize(for: family))

            return Timeline(
                entries: [.init(
                    date: Date(),
                    serverId: selectedList.serverId,
                    listId: selectedList.entityId,
                    listTitle: selectedList.displayString,
                    items: Array(activeItems),
                    family: family
                )],
                policy: Self.reloadPolicy
            )
        } catch {
            Current.Log.error("Error fetching todo items: \(error)")
            return Timeline(
                entries: [.init(
                    date: Date(),
                    serverId: selectedList.serverId,
                    listId: selectedList.entityId,
                    listTitle: selectedList.displayString,
                    items: [],
                    family: family,
                    loadFailed: true
                )],
                policy: Self.reloadPolicy
            )
        }
    }

    func placeholder(in context: some WidgetTimelineContext) -> Entry {
        .init(
            date: Date(),
            serverId: WidgetPreviewSample.serverId,
            listId: "todo.preview",
            listTitle: FrontendStrings.panelShoppingList,
            items: [
                TodoListItem(summary: "Milk", uid: "1", status: "needs_action", description: ""),
                TodoListItem(summary: "Bread", uid: "2", status: "needs_action", description: ""),
                TodoListItem(summary: "Eggs", uid: "3", status: "needs_action", description: ""),
            ],
            family: context.family
        )
    }
}
