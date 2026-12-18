import HADashboardUI
import Shared
import SwiftUI

/// The to-do lists page (`ha-panel-todo`), drawn by the app: the lists are gone between in the
/// view picker a dashboard has (the title menu by default), and the one picked is shown with its
/// items. It opens on the list its address names, else the one last shown, as the frontend
/// keeps it (`selectedTodoEntity`).
struct NativeTodoPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @ObservedObject private var states: DashboardStateStore
    @State private var selection: String?
    /// What this page's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    private let askedList: String?
    private let title: String
    private let barItems: BarItems

    /// - Parameter address: the page's address, whose `entity_id` names the list to open on.
    init(
        viewModel: NativeHomeViewModel,
        address: String?,
        title: String,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        self.viewModel = viewModel
        self.states = viewModel.context.states
        self.askedList = address.flatMap { URLComponents(string: $0)?.queryItems }?
            .first { $0.name == "entity_id" }?.value
        self.title = title
        self.barItems = barItems()
    }

    private var context: DashboardContext {
        viewModel.context
    }

    private var rememberedKey: String {
        "nativeHome.todoList.\(viewModel.server.identifier.rawValue)"
    }

    var body: some View {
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
                    NativeTodoListView(entityId: current, features: TodoLists.features(of: states.entity(current)))
                        .id(current)
                } else {
                    HAEmptyStateView(icon: .clipboardListIcon, description: L10n.NativeHome.Todo.noLists) {}
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(screenTitle)
            .modifier(NativeDashboardViewPickerModifier(
                title: screenTitle,
                views: lists.map { NativeDashboardViewChoice(id: $0.entityId, title: $0.name) },
                selection: current ?? "",
                onSelect: { entityId in
                    selection = entityId
                    UserDefaults.standard.set(entityId, forKey: rememberedKey)
                }
            ))
            .toolbar {
                barItems
                NativeHomeMenuItem(
                    viewModel: viewModel,
                    editTitle: nil,
                    onEdit: {},
                    notificationsSourceID: notificationsSourceID
                )
            }
        }
        .nativeHomeEnvironment(viewModel)
    }
}

#Preview {
    NativeTodoPage(
        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
        address: "/todo",
        title: "To-do lists"
    ) {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
