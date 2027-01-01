import HADashboardUIKit
import SwiftUI

/// The devices page of Home Assistant's settings (`ha-config-devices-dashboard`), drawn the way
/// the app's settings are: every device with its integration, area and battery, searched,
/// filtered and grouped as the frontend's table allows on a phone. A device pushes its page.
public struct DashboardDevicesPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.registriesStrings) private var registriesStrings
    @Environment(\.dashboardAddIntegration) private var addIntegration
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var model = ConfigTableModel<DevicesTable>()
    @State private var registries: ConfigRegistries?
    @State private var hasFailed = false
    @State private var query = ""
    @State private var showsDisabled = false
    @State private var isAdding = false
    @State private var grouping = DevicesTableGrouping.none
    /// Only the devices of one integration, as the integration's page opens the devices.
    private let integration: String?

    public init(host: Host, integration: String? = nil) {
        self.host = host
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
        .searchable(text: $query, prompt: model.table.map { Text(strings.config.devicesSearch($0.rows.count)) })
        .navigationTitle(strings.config.devicesTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if context.hass.user?.isAdmin == true {
                    addButton
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                menu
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
        let unnamed = strings.config.unnamedDevice
        await model.build {
            DevicesTable(
                registries: registries,
                hass: hass,
                unnamed: unnamed,
                integrationName: presenter.integrationName,
                state: { states[$0] }
            )
        }
    }

    private func list(_ table: DevicesTable) -> some View {
        let rows = table.rows(matching: query, showingDisabled: showsDisabled, integration: integration)
        return HAInsetList {
            if rows.isEmpty {
                Section {
                    DashboardConfigEmptyRow(text: query.isEmpty ? strings.config.devicesNone : strings.config.noResults)
                }
            }
            ForEach(DevicesTable.groups(of: rows, by: grouping)) { group in
                Section {
                    ForEach(group.rows) { row in
                        NavigationLink {
                            RegistriesDestinationOr(address: RegistriesRoute.device(deviceId: row.device.id).address) {
                                DashboardDevicePage(host: host, deviceId: row.device.id)
                            }
                            .modifier(host.surroundings())
                        } label: {
                            DashboardDeviceRow(row: row)
                        }
                    }
                } header: {
                    if grouping != .none {
                        Text(group.title ?? strings.config.ungrouped)
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private var addButton: some View {
        Button {
            if addIntegration == nil {
                host.presentUnavailable(registriesStrings.devices.addDevice)
            } else {
                isAdding = true
            }
        } label: {
            Label(registriesStrings.devices.addDevice, systemSymbol: .plus)
        }
        .sheet(isPresented: $isAdding) {
            NavigationStack {
                // For the integration whose devices are listed, as the frontend's filter has it.
                addIntegration?(integration.map(DashboardAddIntegrationStart.device) ?? .all, onFinish: { _ in
                    Task { await load() }
                })
            }
            .modifier(host.surroundings())
        }
    }

    private var menu: some View {
        Menu {
            Section(strings.config.status) {
                DashboardConfigMenuCheck(title: strings.config.statusDisabled, isOn: $showsDisabled)
            }
            Menu(grouping == .none ? strings.config.dontGroup : strings.config.groupBy(title(of: grouping))) {
                ForEach(DevicesTableGrouping.allCases, id: \.self) { option in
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

    private func title(of grouping: DevicesTableGrouping) -> String {
        switch grouping {
        case .none: strings.config.dontGroup
        case .area: strings.config.columnArea
        case .integration: strings.config.columnIntegration
        case .manufacturer: strings.config.columnManufacturer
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
        DashboardDevicesPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
