import HADashboardUIKit
import SwiftUI

/// The automations, scenes or scripts page of Home Assistant's settings (`ha-automation-picker`,
/// `ha-scene-dashboard`, `ha-script-picker`), drawn the way the app's settings are: each with when
/// it last ran, grouped by category, an automation with its switch, a scene with Activate and a
/// script with Run. A row pushes a read-only page about it, which leads to its editor; the bar's
/// plus creates one, from scratch or from a blueprint. Opened from a blueprint, it lists what uses the
/// blueprint until that filter is cleared (`ha-filter-blueprints`).
public struct DashboardAutomationsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dashboardAutomationsStrings) private var automationsStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var model = ConfigTableModel<AutomationsTable>()
    private let kind: ConfigAutomationKind
    @State private var registries: ConfigRegistries?
    @State private var categories: [ConfigCategory] = []
    @State private var hasFailed = false
    /// The server's version, which says what documentation to open.
    @State private var version: String?
    @State private var query = ""
    /// The path of the blueprint whose users alone are listed.
    @State private var blueprint: String?
    @State private var blueprintName: String?
    /// The entities that use the blueprint, once read.
    @State private var blueprintUsers: Set<String> = []
    @State private var isCreating = false

    /// - Parameter blueprint: the path of a blueprint, to list what uses it.
    public init(host: Host, kind: ConfigAutomationKind, blueprint: String? = nil) {
        self.host = host
        self.kind = kind
        _blueprint = State(initialValue: blueprint)
    }

    private var title: String {
        switch kind {
        case .automation: strings.config.automationsTitle
        case .scene: strings.config.scenesTitle
        case .script: strings.config.scriptsTitle
        }
    }

    public var body: some View {
        Group {
            if let table = model.table {
                list(table)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        // From the start, and not once the list is there: that would be in the middle of the push,
        // and the bar would be laid out again while it animates.
        .searchable(text: $query, prompt: searchPrompt)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                DashboardAutomationCreateButton(host: host, kind: kind) {
                    isCreating = true
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    DashboardCategoriesPage(host: host, scope: kind.categoryScope)
                        .modifier(host.surroundings())
                } label: {
                    Label(strings.config.categoriesTitle, systemSymbol: .tag)
                }
            }
        }
        .modifier(DashboardAutomationCreation(host: host, kind: kind, isPresented: $isCreating))
        .task(id: kind) {
            await load()
        }
        .onReceive(context.$hass.dropFirst()) { _ in
            Task { await buildTable() }
        }
    }

    private var searchPrompt: Text? {
        guard let count = model.table?.rows.count else {
            return nil
        }
        return switch kind {
        case .automation: Text(strings.config.automationsSearch(count))
        case .scene: Text(strings.config.scenesSearch(count))
        case .script: Text(strings.config.scriptsSearch(count))
        }
    }

    private func list(_ table: AutomationsTable) -> some View {
        let groups = table.groups(
            matching: query,
            categories: categories,
            among: blueprint == nil ? nil : blueprintUsers
        )
        return HAInsetList {
            if let blueprint {
                blueprintFilter(blueprint)
            }
            if table.rows.isEmpty {
                DashboardAutomationsEmptyView(kind: kind, version: version)
                    .listRowBackground(Color.clear)
            } else if groups.isEmpty {
                Section {
                    DashboardConfigEmptyRow(text: strings.config.noResults)
                }
            }
            ForEach(groups) { group in
                Section {
                    ForEach(group.rows) { row in
                        NavigationLink {
                            DashboardAutomationDetailPage(host: host, entityId: row.entityId)
                                .modifier(host.surroundings())
                        } label: {
                            DashboardAutomationRow(kind: kind, row: row, states: context.states)
                        }
                    }
                } header: {
                    if categories.isEmpty {
                        EmptyView()
                    } else if let category = group.category {
                        Label {
                            Text(category.name)
                        } icon: {
                            if let icon = category.icon {
                                MaterialDesignIconsImage(
                                    icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .tagIcon),
                                    size: 16
                                )
                            }
                        }
                    } else {
                        Text(strings.config.ungrouped)
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    /// The blueprint the list is filtered by, with the way to list everything again.
    private func blueprintFilter(_ path: String) -> some View {
        Section(automationsStrings.blueprints.title) {
            HStack {
                Text(blueprintName ?? path)
                Spacer(minLength: DesignSystem.Spaces.one)
                Button {
                    blueprint = nil
                } label: {
                    Label(pagesStrings.core.clearFilters, systemSymbol: .xmarkCircleFill)
                        .labelStyle(.iconOnly)
                }
                .buttonStyle(.haBorderless)
                .tint(Color(uiColor: .tertiaryLabel))
            }
        }
    }

    /// What uses the blueprint (`search/related`), and what the blueprint is called. Without an
    /// answer nothing is listed, as if nothing used it, rather than everything.
    private func loadBlueprint() async {
        guard let path = blueprint, let domain = AutomationsItemDomain(rawValue: kind.rawValue) else {
            return
        }
        let type: RelatedItemType = kind == .script ? .scriptBlueprint : .automationBlueprint
        let related = await host.config(.related(type, id: path), RelatedItems.init(value:))
        blueprintUsers = Set(related?[kind == .script ? .script : .automation] ?? [])
        if let host = host as? any DashboardAutomationsHost,
           case let .success(value) = await host.automations(.blueprints(domain: domain)) {
            blueprintName = Blueprint.list(from: value, domain: domain).first { $0.path == path }?.name
        }
    }

    private func load() async {
        await loadBlueprint()
        async let reading = ConfigRegistries.load(from: host)
        async let readingCategories = host.config(
            .categories(scope: kind.categoryScope),
            ConfigCategory.list(from:)
        )
        let loaded = await reading
        categories = await readingCategories ?? categories
        hasFailed = loaded == nil
        registries = loaded ?? registries
        await buildTable()
        if case let .success(configuration) = await host.system(.coreConfiguration) {
            version = configuration["version"]?.stringValue
        }
    }

    /// The rows as the states have them now; each follows its own entity from then on.
    private func buildTable() async {
        guard let registries else {
            return
        }
        let (kind, hass, presenter, states) = (kind, context.hass, context.presenter, context.states.snapshot)
        await model.build {
            AutomationsTable(
                kind: kind,
                registries: registries,
                hass: hass,
                live: { states[$0].map(AutomationsLiveState.init(entity:)) },
                name: { presenter.name(entityId: $0, entity: states[$0]) }
            )
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAutomationsPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .automation
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
