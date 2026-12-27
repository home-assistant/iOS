import HADashboardPanelsKit
import SwiftUI

/// The Modbus panel (`modbus-config-dashboard`): how many units are talked to over how many
/// connections, and the connections, each with its address, its transport (and that it is a hub
/// written in YAML), whether it is up (a serial port is open or closed; a network connection is
/// connected or not), who holds it with the units each talks to (an integration's entry leads to
/// the integration's page), and for a serial one the way to the serial ports. The bar's button
/// reads everything again.
struct ModbusDashboardPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[ModbusConnection]>.loading
    @State private var entries: [String: ConfigEntry] = [:]

    init(host: Host) {
        self.host = host
    }

    private var strings: DashboardModbusStrings {
        integrationsStrings.modbus
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                IntegrationPageScroll {
                    HAAlertView(message ?? "", title: strings.loadingError, alertType: .error)
                }
            case let .loaded(connections):
                if connections.isEmpty {
                    HAEmptyStateView(
                        icon: .transitConnectionVariantIcon,
                        heading: strings.noConnections,
                        description: strings.noConnectionsDescription
                    ) {}
                } else {
                    content(connections)
                }
            }
        }
        .navigationTitle(strings.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await load()
                    }
                } label: {
                    Label(integrationsStrings.refresh, systemSymbol: .arrowClockwise)
                }
            }
        }
        .task {
            await load()
        }
    }

    private func content(_ connections: [ModbusConnection]) -> some View {
        let isUp = connections.contains(where: \.isConnected)
        return IntegrationPageScroll {
            HAGroupedList {
                IntegrationStatusRow(
                    level: isUp ? .online : .offline,
                    status: strings.statusSummary(connections.reduce(0) { $0 + $1.unitCount }, connections.count),
                    detail: strings.connections,
                    domain: "modbus"
                )
            }
            IntegrationSectionHeader(strings.connections)
            Text(strings.connectionsDescription)
                .haFont(.system(size: 14))
                .foregroundStyle(.secondary)
            ForEach(connections) { connection in
                HAGroupedList {
                    HAListItemValue(label: connection.endpointTarget) {
                        HStack(spacing: DesignSystem.Spaces.half) {
                            Circle()
                                .fill(connection.isConnected ? Color.haSuccessColor : Color.haErrorColor)
                                .frame(width: 8, height: 8)
                            Text(stateName(connection))
                        }
                    }
                    HAListItemValue(label: secondaryName(connection), value: "")
                    ForEach(connection.holders) { holder in
                        self.holder(holder, of: connection)
                    }
                    if connection.serialDevice != nil, host.context.hass.components.contains("usb") {
                        IntegrationLinkRow(
                            path: "/config/serial",
                            headline: strings.viewSerialPort,
                            icon: .cableDataIcon,
                            onUnavailable: { host.presentUnavailable(strings.viewSerialPort) }
                        )
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    /// A YAML hub is named by the key it is configured under, and an entry removed while the
    /// connection was listed has nowhere to lead.
    @ViewBuilder
    private func holder(_ holder: ModbusConnection.Holder, of connection: ModbusConnection) -> some View {
        let units = strings.units(holder.units.count, holder.units.map(String.init).joined(separator: ", "))
        if connection.source != .yaml, let entry = entries[holder.id] {
            IntegrationLinkRow(
                path: "/config/integrations/integration/\(entry.domain)#config_entry=\(holder.id)",
                headline: entry.title,
                supportingText: units,
                icon: .puzzleIcon,
                onUnavailable: { host.presentUnavailable(entry.title) }
            )
        } else {
            HAListItemButton(
                headline: holder.id,
                supportingText: units,
                icon: connection.source == .yaml ? .fileDocumentOutlineIcon : .puzzleIcon,
                endIcon: nil
            ) {}
                .disabled(true)
        }
    }

    private func transportName(_ connection: ModbusConnection) -> String {
        switch connection.transport {
        case .tcp: strings.transportTcp
        case .udp: strings.transportUdp
        case .serial: strings.transportSerial
        case .unknown: connection.transportName
        }
    }

    private func secondaryName(_ connection: ModbusConnection) -> String {
        connection.source == .yaml
            ? "\(transportName(connection)) • \(strings.configuredInYaml)"
            : transportName(connection)
    }

    private func stateName(_ connection: ModbusConnection) -> String {
        if connection.serialDevice != nil {
            return connection.isConnected ? strings.stateOpen : strings.stateClosed
        }
        return connection.isConnected ? strings.stateConnected : strings.stateNotConnected
    }

    private func load() async {
        switch await host.integrations(.modbus(.connections)) {
        case let .success(value):
            if case let .success(list) = await host.integrations(.modbus(.configEntries)) {
                entries = Dictionary(
                    ConfigEntry.list(from: list).map { ($0.entryId, $0) },
                    uniquingKeysWith: { first, _ in first }
                )
            }
            state = .loaded(ModbusConnection.list(from: value))
        case let .failure(failure):
            state = .failed(failure.message)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ModbusDashboardPage(host: host)
    }
    .environmentObject(host.context)
}
