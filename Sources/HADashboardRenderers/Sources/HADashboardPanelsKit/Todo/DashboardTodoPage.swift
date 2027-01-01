import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The to-do lists page (`ha-panel-todo`), drawn by the app: the lists are gone between in the
/// view picker a dashboard has (the title menu by default), and the one picked is shown with its
/// items. It opens on the list its address names, else the one last shown, as the frontend
/// keeps it (`selectedTodoEntity`).
public struct DashboardTodoPage<Host: DashboardPanelsHost, BarItems: ToolbarContent, MenuItems: ToolbarContent>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host
    @ObservedObject private var states: DashboardStateStore
    @State private var selection: String?

    private let askedList: String?
    private let title: String
    private let barItems: BarItems
    private let menuItems: MenuItems

    /// - Parameter address: the page's address, whose `entity_id` names the list to open on.
    public init(
        host: Host,
        address: String?,
        title: String,
        @ToolbarContentBuilder barItems: () -> BarItems,
        @ToolbarContentBuilder menuItems: () -> MenuItems
    ) {
        self.host = host
        self.states = host.context.states
        self.askedList = address.flatMap { URLComponents(string: $0)?.queryItems }?
            .first { $0.name == "entity_id" }?.value
        self.title = title
        self.barItems = barItems()
        self.menuItems = menuItems()
    }

    private var context: DashboardContext {
        host.context
    }

    private var rememberedKey: String {
        "nativeHome.todoList.\(host.storageKey)"
    }

    public var body: some View {
        let lists = TodoLists.lists(entities: states.all, presenter: context.presenter)
        let current = selection.flatMap { id in lists.first { $0.entityId == id }?.entityId }
            ?? TodoLists.initialList(
                asked: askedList,
                remembered: UserDefaults.standard.string(forKey: rememberedKey),
                lists: lists
            )
        let screenTitle = current.flatMap { id in lists.first { $0.entityId == id }?.name } ?? title
        NavigationStack {
            Group {
                if let current {
                    DashboardTodoListView(entityId: current, features: TodoLists.features(of: states.entity(current)))
                        .id(current)
                } else {
                    HAEmptyStateView(icon: .clipboardListIcon, description: strings.todoNoLists) {}
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(screenTitle)
            .modifier(host.viewPicker(
                title: screenTitle,
                views: lists.map { DashboardViewChoice(id: $0.entityId, title: $0.name) },
                selection: current ?? "",
                onSelect: { entityId in
                    selection = entityId
                    UserDefaults.standard.set(entityId, forKey: rememberedKey)
                }
            ))
            .toolbar {
                barItems
                menuItems
            }
        }
        .modifier(host.surroundings())
    }
}

#Preview {
    DashboardTodoPage(
        host: DashboardPanelsPreviewHost(),
        address: "/todo",
        title: "To-do lists"
    ) {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    } menuItems: {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .ellipsis)
        }
    }
}
