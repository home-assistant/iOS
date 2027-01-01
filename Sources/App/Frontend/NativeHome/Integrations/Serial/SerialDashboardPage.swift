import HADashboardPanelsKit
import Shared
import SwiftUI

/// The Serial panel (`serial-config-dashboard`), drawn the way the system's list is: how many of the
/// connected ports are in use and whether any is missing, then the ports that are used, those that
/// are free and those that are not connected, each with what uses it, the Modbus connection that runs
/// over it, and the integrations that discovered what is on it, ready to be set up. A port opens its
/// information; the bar's button reads everything again.
struct SerialDashboardPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<SerialPorts>.loading
    /// The paths Modbus's serial connections are open on.
    @State private var modbusDevices: Set<String> = []
    @State private var shown: SerialPort?
    @State private var flow: DataEntryFlowStart?

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
                    .haInsetListPage()
            case let .failed(message):
                HAEmptyStateView(
                    icon: .alertCircleOutlineIcon,
                    heading: FrontendStrings.uiPanelConfigSerialLoadingError,
                    description: message
                ) {}
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .haInsetListPage()
            case let .loaded(ports):
                if ports.isEmpty {
                    HAEmptyStateView(icon: .cableDataIcon, heading: FrontendStrings.uiPanelConfigSerialNoPorts) {}
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .haInsetListPage()
                } else {
                    list(ports)
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigSerialTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await load()
                    }
                } label: {
                    Label(FrontendStrings.uiCommonRefresh, systemSymbol: .arrowClockwise)
                }
            }
        }
        .sheet(item: $shown) { port in
            NavigationStack {
                SerialPortInfoView(port: port)
            }
            .modifier(host.surroundings())
        }
        .dashboardDataEntryFlow(host: host, start: $flow) { _ in
            Task {
                await load()
            }
        }
        .task {
            await load()
        }
    }

    private func list(_ ports: SerialPorts) -> some View {
        HAInsetList {
            Section {
                IntegrationStatusLabel(
                    level: ports.disconnected.isEmpty ? .online : .warning,
                    status: ports.status,
                    detail: ports.summary,
                    mark: .cableDataIcon
                )
            }
            section(
                ports.connected,
                title: FrontendStrings.uiPanelConfigSerialConnected,
                description: FrontendStrings.uiPanelConfigSerialConnectedDescription
            )
            section(
                ports.available,
                title: FrontendStrings.uiPanelConfigSerialAvailable,
                description: FrontendStrings.uiPanelConfigSerialAvailableDescription
            )
            section(
                ports.disconnected,
                title: FrontendStrings.uiPanelConfigSerialDisconnected,
                description: FrontendStrings.uiPanelConfigSerialDisconnectedDescription
            )
        }
        .refreshable {
            await load()
        }
    }

    @ViewBuilder
    private func section(_ ports: [SerialPort], title: String, description: String) -> some View {
        if !ports.isEmpty {
            Section {
                ForEach(ports) { port in
                    SerialPortRow(
                        port: port,
                        integrationName: host.context.presenter.integrationName,
                        showInformation: { shown = port }
                    )
                    uses(of: port)
                        // Under the port's name, past its icon: they are the port's.
                        .padding(.leading, 40)
                }
            } header: {
                Text(title)
            } footer: {
                Text(description)
            }
        }
    }

    @ViewBuilder
    private func uses(of port: SerialPort) -> some View {
        ForEach(Array(port.consumers.enumerated()), id: \.offset) { _, consumer in
            SerialConsumerRow(host: host, consumer: consumer)
        }
        if port.isUsedByModbus(devices: modbusDevices) {
            IntegrationBrandLinkRow(
                path: ModbusRoute.dashboard.address,
                title: FrontendStrings.uiPanelConfigSerialUsedByModbus,
                onUnavailable: { host.presentUnavailable(FrontendStrings.uiPanelConfigSerialUsedByModbus) },
                icon: { MaterialDesignIconsImage(icon: .transitConnectionVariantIcon, size: 24) }
            )
        }
        ForEach(port.discoveryFlows) { discovery in
            Button {
                flow = .resume(type: .configFlow, flowId: discovery.id, handler: discovery.domain)
            } label: {
                HStack(spacing: .zero) {
                    DashboardIntegrationIcon(domain: discovery.domain, size: 24)
                        .frame(width: 40, alignment: .leading)
                    Text(FrontendStrings.format(
                        FrontendStrings.uiPanelConfigSerialDiscoveredBy,
                        ["integration": host.context.presenter.integrationName(discovery.domain)]
                    ))
                }
            }
        }
    }

    /// Modbus only says more of the ports: that it cannot be read is no failure of the page.
    private func load() async {
        async let ports = host.integrations(.serial(.ports))
        if host.context.hass.components.contains("modbus"),
           case let .success(value) = await host.integrations(.modbus(.connections)) {
            modbusDevices = Set(ModbusConnection.list(from: value).compactMap(\.serialDevice))
        } else {
            modbusDevices = []
        }
        switch await ports {
        case let .success(value):
            state = .loaded(SerialPorts(SerialPort.list(from: value)))
        case let .failure(failure):
            state = .failed(failure.message)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        SerialDashboardPage(host: host)
    }
    .environmentObject(host.context)
}
