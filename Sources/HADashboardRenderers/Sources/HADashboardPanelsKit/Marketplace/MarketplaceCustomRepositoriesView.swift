import HADashboardUIKit
import SwiftUI

/// The list of custom repositories, once the Marketplace loaded.
struct MarketplaceCustomRepositoriesView<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @ObservedObject private var model: DashboardMarketplaceModel<Host>
    @StateObject private var actions: MarketplaceActions<Host>
    @State private var search = ""
    @State private var editMode = EditMode.inactive
    @State private var selection: Set<String> = []
    @State private var isAdding = false

    init(model: DashboardMarketplaceModel<Host>) {
        self.model = model
        self._actions = StateObject(wrappedValue: MarketplaceActions(model: model))
    }

    private func repositories(search: String = "") -> [MarketplaceRepository] {
        MarketplaceCustomRepositories.list(
            in: model.repositories ?? [],
            types: model.types,
            search: search,
            typeName: strings.name(of:)
        )
    }

    /// Forgetting an installed one would leave its files running.
    private var removable: [MarketplaceRepository] {
        repositories().filter { selection.contains($0.id) && !$0.isInstalled }
    }

    var body: some View {
        let all = repositories()
        return Group {
            if all.isEmpty {
                HAEmptyStateView(icon: .linkVariantIcon, description: strings.customRepositoriesNoRepositories) {
                    EmptyView()
                }
                .padding(DesignSystem.Spaces.three)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .haInsetListPage()
            } else {
                list
                    .searchable(text: $search, prompt: Text(strings.dashboardSearch(all.count)))
            }
        }
        .navigationTitle(strings.customRepositoriesTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if editMode.isEditing {
                    selectionMenu
                } else {
                    toolbar(hasRepositories: !all.isEmpty)
                }
            }
        }
        .environment(\.editMode, $editMode)
        .refreshable { await model.reload() }
        .marketplaceActions(actions)
        .marketplaceAddFromLink(isPresented: $isAdding, model: model)
    }

    private var list: some View {
        HAInsetList(selection: $selection) {
            Section {
                ForEach(repositories(search: search)) { repository in
                    MarketplaceCustomRepositoryRow(repository: repository) {
                        actions.open(.repository(id: repository.id))
                    } onRemove: {
                        actions.remove(repository)
                    }
                    .tag(repository.id)
                }
            }
        }
    }

    @ViewBuilder
    private func toolbar(hasRepositories: Bool) -> some View {
        Button {
            isAdding = true
        } label: {
            Label(strings.tabsAddFromLink, systemSymbol: .plus)
        }
        if hasRepositories {
            Button {
                editMode = .active
            } label: {
                Label(strings.enterSelectionMode, systemSymbol: .checkmarkCircle)
            }
        }
    }

    private var selectionMenu: some View {
        Menu {
            Button(strings.selectAll) {
                selection = Set(repositories(search: search).map(\.id))
            }
            Button(strings.selectNone) {
                selection = []
            }
            Button(strings.remove, role: .destructive) {
                actions.remove(removable, onStart: stopSelecting)
            }
            .disabled(removable.isEmpty)
            Button(strings.exitSelectionMode, action: stopSelecting)
        } label: {
            Label(strings.menu, systemSymbol: .checkmarkCircleFill)
        }
    }

    private func stopSelecting() {
        selection = []
        editMode = .inactive
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return NavigationStack {
        MarketplaceGate(host: host) { model in
            MarketplaceCustomRepositoriesView(model: model)
        }
    }
    .marketplaceDestination(host: host)
    .environmentObject(host.context)
}
