import HADashboardUIKit
import SwiftUI

/// The entities page of Home Assistant's settings (`ha-config-entities`), drawn the way the app's
/// settings are: every entity, the disabled ones too, searched, filtered by status and grouped as
/// the frontend's table allows on a phone, the enabled ones by device to begin with. An entity
/// pushes its settings.
public struct DashboardEntitiesPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var model = ConfigTableModel<EntitiesTable>()
    @State private var registries: ConfigRegistries?
    @State private var hasFailed = false
    @State private var query = ""
    @State private var status = EntityStatusFilter.defaultSelection
    @State private var grouping = EntitiesTableGrouping.device
    /// Only the entities of one integration's entry, as an integration's page opens them.
    private let configEntryId: String?
    /// Only the entities of one integration, by its domain, as its page opens all of them.
    private let integration: String?

    public init(host: Host, configEntryId: String? = nil, integration: String? = nil) {
        self.host = host
        self.configEntryId = configEntryId
        self.integration = integration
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
        // From the start, so that the bar is not laid out again in the middle of the push.
        .searchable(text: $query, prompt: model.table.map { Text(strings.config.entitiesSearch($0.rows.count)) })
        .navigationTitle(strings.config.entitiesTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Section(strings.config.status) {
                        ForEach(EntityStatusFilter.allCases, id: \.self) { option in
                            DashboardConfigMenuCheck(title: title(of: option), isOn: Binding(
                                get: { status.contains(option) },
                                set: { isOn in
                                    if isOn {
                                        status.insert(option)
                                    } else {
                                        status.remove(option)
                                    }
                                }
                            ))
                        }
                    }
                    Menu(grouping == .none ? strings.config.dontGroup : strings.config.groupBy(title(of: grouping))) {
                        ForEach(EntitiesTableGrouping.allCases, id: \.self) { option in
                            DashboardConfigMenuCheck(title: title(of: option), isOn: Binding(
                                get: { grouping == option },
                                set: { _ in grouping = option }
                            ))
                        }
                    }
                } label: {
                    Label(strings.config.filters, systemSymbol: .line3HorizontalDecrease)
                }
            }
        }
        .task {
            await load()
        }
        .onReceive(context.$hass.dropFirst()) { _ in
            Task { await buildTable() }
        }
    }

    private func buildTable() async {
        guard let registries else {
            return
        }
        let (hass, presenter, states) = (context.hass, context.presenter, context.states.snapshot)
        let (configEntryId, integration) = (configEntryId, integration)
        await model.build {
            let entryIds: Set<String>? = configEntryId.map { [$0] } ?? integration.map { registries.entryIds(of: $0) }
            let scoped = entryIds.map { entryIds in
                ConfigRegistries(
                    devices: registries.devices,
                    entities: registries.entities.filter { $0.configEntryId.map(entryIds.contains) ?? false },
                    configEntries: registries.configEntries
                )
            } ?? registries
            return EntitiesTable(
                registries: scoped,
                hass: hass,
                stateIds: entryIds == nil ? hass.entityIds : [],
                state: { states[$0] },
                name: { entityId, entity in presenter.name(entityId: entityId, entity: entity) },
                integrationName: presenter.integrationName
            )
        }
    }

    private func list(_ table: EntitiesTable) -> some View {
        let rows = table.rows(matching: query, status: status)
        return HAInsetList {
            if rows.isEmpty {
                Section {
                    DashboardConfigEmptyRow(
                        text: query.isEmpty ? strings.config.entitiesNoEntities : strings.config
                            .noResults
                    )
                }
            } else {
                ForEach(EntitiesTable.groups(of: rows, by: grouping, statusName: title(of:))) { group in
                    section(group)
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func section(_ group: TableGroup<EntitiesTableRow>) -> some View {
        Section {
            ForEach(group.rows) { row in
                NavigationLink {
                    DashboardMoreInfoSettingsScreen(entityId: row.entityId)
                        .modifier(host.surroundings())
                } label: {
                    DashboardEntityRow(
                        row: row,
                        status: row.status.map(title(of:)),
                        showsDevice: grouping != .device || group.title == nil
                    )
                }
            }
        } header: {
            if grouping != .none {
                Text(group.title ?? strings.config.ungrouped)
            }
        }
    }

    private func title(of grouping: EntitiesTableGrouping) -> String {
        switch grouping {
        case .none: strings.config.dontGroup
        case .device: strings.config.columnDevice
        case .area: strings.config.columnArea
        case .integration: strings.config.columnIntegration
        case .domain: strings.config.columnDomain
        case .availability: strings.config.columnAvailability
        case .visibility: strings.config.columnVisibility
        case .enabled: strings.config.statusEnabled
        }
    }

    private func title(of status: EntityStatusFilter) -> String {
        switch status {
        case .available: strings.config.statusAvailable
        case .unavailable: strings.config.statusUnavailable
        case .enabled: strings.config.statusEnabled
        case .disabled: strings.config.statusDisabled
        case .visible: strings.config.statusVisible
        case .hidden: strings.config.statusHidden
        case .readOnly: strings.config.statusReadOnly
        case .restored: strings.config.statusNotProvided
        }
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        hasFailed = loaded == nil
        registries = loaded ?? registries
        await buildTable()
    }
}

#Preview {
    NavigationStack {
        DashboardEntitiesPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
