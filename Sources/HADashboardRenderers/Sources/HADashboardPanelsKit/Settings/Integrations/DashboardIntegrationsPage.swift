import HADashboardUIKit
import SwiftUI

/// The integrations page of Home Assistant's settings (`ha-config-integrations-dashboard`), drawn
/// the way the app's settings are: the discovered devices, then an integration a row, with how
/// many devices or entities it has, or what is wrong with its entries. The ignored and the
/// disabled ones when asked for. An integration pushes its page; "Add integration" lists every
/// integration the server can set up, and runs the flow of the one picked.
public struct DashboardIntegrationsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dashboardAddIntegration) private var addIntegration
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var model = ConfigTableModel<IntegrationsOverview>()
    @State private var registries: ConfigRegistries?
    @State private var hasFailed = false
    @State private var query = ""
    @State private var showsIgnored = false
    @State private var showsDisabled = false
    @State private var isAdding = false

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            if let overview = model.table {
                list(overview)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        // From the start, so that the bar is not laid out again in the middle of the push.
        .searchable(text: $query, prompt: strings.config.integrationsSearch)
        .navigationTitle(strings.config.integrationsTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if addIntegration == nil {
                        host.presentUnavailable(strings.flow.addIntegration)
                    } else {
                        isAdding = true
                    }
                } label: {
                    Label(strings.flow.addIntegration, systemSymbol: .plus)
                }
                .sheet(isPresented: $isAdding) {
                    NavigationStack {
                        addIntegration?(onFinish: { _ in
                            Task { await load() }
                        })
                    }
                    .modifier(host.surroundings())
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    DashboardConfigMenuCheck(title: strings.config.integrationsShowIgnored, isOn: $showsIgnored)
                    DashboardConfigMenuCheck(title: strings.config.integrationsShowDisabled, isOn: $showsDisabled)
                } label: {
                    Label(strings.config.filters, systemSymbol: .ellipsis)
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

    private func list(_ overview: IntegrationsOverview) -> some View {
        let configured = overview.configured.filter { $0.matches(query) }
        return HAInsetList {
            if query.isEmpty, !host.discoveredFlowIds.isEmpty {
                Section {
                    NavigationLink {
                        DashboardDiscoveredDevicesPage(host: host)
                            .modifier(host.surroundings())
                    } label: {
                        HStack {
                            Label(strings.config.integrationsDiscovered, systemSymbol: .magnifyingglass)
                            Spacer()
                            Text(host.discoveredFlowIds.count, format: .number)
                                .haTextStyle(.secondary)
                        }
                    }
                }
            }
            Section {
                if configured.isEmpty {
                    DashboardConfigEmptyRow(
                        text: query.isEmpty ? strings.config.integrationsNone : strings.config.integrationsNoneFound
                    )
                }
                ForEach(configured) { card in
                    link(card)
                }
            } header: {
                if showsIgnored || showsDisabled {
                    Text(strings.config.integrationsConfigured)
                }
            }
            if showsIgnored {
                Section(strings.config.integrationsIgnored) {
                    ForEach(overview.ignored.filter { $0.matches(query) }) { card in
                        link(card)
                    }
                }
            }
            if showsDisabled {
                Section(strings.config.integrationsDisabled) {
                    ForEach(overview.disabled.filter { $0.matches(query) }) { card in
                        link(card)
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func link(_ card: IntegrationCard) -> some View {
        NavigationLink {
            RegistriesDestinationOr(address: RegistriesRoute.integration(domain: card.domain).address) {
                DashboardIntegrationPage(host: host, domain: card.domain)
            }
            .modifier(host.surroundings())
        } label: {
            DashboardIntegrationRow(card: card)
        }
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        hasFailed = loaded == nil
        registries = loaded ?? registries
        await buildTable()
    }

    private func buildTable() async {
        guard let registries else {
            return
        }
        let presenter = context.presenter
        await model.build {
            IntegrationsOverview(registries: registries, integrationName: presenter.integrationName)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardIntegrationsPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
