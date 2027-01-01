import HADashboardUIKit
import SwiftUI

/// The network page of Home Assistant's settings (`ha-config-section-network`), drawn the way the
/// app's settings are, with everything the frontend's page changes: on a server that runs a
/// Supervisor the host's name and its network interfaces, then the addresses Home Assistant shares
/// with other devices, the HTTP server, the adapters the integrations use, and the browsers of
/// what the server discovers on the network.
///
/// A change of the HTTP server restarts Home Assistant on it as a trial: when one waits to be
/// confirmed, the page asks about it over everything, as the frontend does as soon as it connects
/// (``DashboardHTTPPendingConfigView``).
public struct DashboardNetworkSettingsPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<DashboardNetworkSettings>.loading
    /// Counts the times the page was read, so that a section starts again from what was read.
    @State private var generation = 0
    @State private var pendingHTTP: HTTPConfigState?

    /// The browsers of what is discovered, each an integration (`NETWORK_BROWSERS`).
    static var browsers: [String] { ["dhcp", "ssdp", "zeroconf"] }

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(settings):
                list(settings)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.networkTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await load()
            // The addresses are read again when they change on the server.
            for await _ in host.events(ofType: "core_config_updated") {
                await load()
            }
        }
        .sheet(isPresented: Binding(get: { pendingHTTP != nil }, set: { isPresented in
            if !isPresented {
                pendingHTTP = nil
            }
        })) {
            if let pendingHTTP {
                NavigationStack {
                    DashboardHTTPPendingConfigView(host: host, state: pendingHTTP) {
                        self.pendingHTTP = nil
                        Task {
                            await load()
                        }
                    }
                }
                .interactiveDismissDisabled()
                .haSystemSpinners()
            }
        }
    }

    private func list(_ settings: DashboardNetworkSettings) -> some View {
        HAInsetList {
            if settings.hasSupervisor {
                if let hostname = settings.hostname {
                    DashboardNetworkHostnameSection(host: host, hostname: hostname)
                }
                if !settings.interfaces.isEmpty {
                    DashboardNetworkInterfacesSection(host: host, interfaces: settings.interfaces) {
                        await load()
                    }
                }
            }
            if let urls = settings.urls {
                DashboardNetworkURLSection(host: host, form: urls, http: settings.http)
            }
            if let http = settings.http {
                DashboardNetworkHTTPSection(host: host, state: http)
            }
            if let adapters = settings.adapters {
                DashboardNetworkAdaptersSection(host: host, selection: adapters)
            }
            if settings.hasBrowsers {
                Section {
                    browserRow("/config/dhcp", strings.networkDHCP, strings.networkDHCPInfo)
                    browserRow("/config/ssdp", strings.networkSSDP, strings.networkSSDPInfo)
                    browserRow("/config/zeroconf", strings.networkZeroconf, strings.networkZeroconfInfo)
                } header: {
                    Text(strings.networkDiscoveryTitle)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        // What was read again replaces what the sections were editing.
        .id(generation)
        .refreshable {
            await load()
        }
    }

    private func browserRow(_ path: String, _ title: String, _ description: String) -> some View {
        DashboardConfigNavigationRow(
            path: path,
            title: title,
            description: description,
            onUnavailable: { host.presentUnavailable(title) }
        )
    }

    private func load() async {
        guard case let .success(configuration) = await host.systemPages(.coreConfig) else {
            if state.value == nil {
                state = .failed(nil)
            }
            return
        }
        let components = Set(configuration["components"]?.stringArrayValue ?? [])
        var settings = DashboardNetworkSettings(
            hasSupervisor: components.contains("hassio"),
            hasBrowsers: Self.browsers.contains(where: components.contains)
        )
        var supervisorInterfaces: HADashboardValue?
        if settings.hasSupervisor {
            if case let .success(info) = await host.systemPages(.hostInfo) {
                settings.hostname = info["hostname"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
            }
            supervisorInterfaces = try? await host.systemPages(.supervisorNetworkInfo).get()
            settings.interfaces = SupervisorNetworkInterface.interfaces(of: supervisorInterfaces)
        }
        let cloudStatus = components.contains("cloud") ? try? await host.systemPages(.networkCloudStatus).get() : nil
        if case let .success(urls) = await host.systemPages(.networkURLs) {
            settings.urls = NetworkURLForm(urls: urls, configuration: configuration, cloudStatus: cloudStatus)
        }
        if case let .success(http) = await host.systemPages(.httpConfig) {
            settings.http = HTTPConfigState(value: http)
        }
        if components.contains("network"), case let .success(network) = await host.systemPages(.networkAdapters) {
            settings.adapters = NetworkAdaptersSelection(value: network)
                .keeping(interfaces: Set(settings.interfaces.map(\.name)))
        }
        state = .loaded(settings)
        generation += 1
        if settings.http?.needsConfirmation == true, host.context.hass.user?.isAdmin == true {
            pendingHTTP = settings.http
        }
    }
}

#Preview {
    NavigationStack {
        DashboardNetworkSettingsPage(host: SystemPagesMachineFixtures.host())
    }
}
