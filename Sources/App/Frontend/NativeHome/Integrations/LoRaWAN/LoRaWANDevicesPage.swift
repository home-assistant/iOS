import HADashboardPanelsKit
import Shared
import SwiftUI

/// The devices heard over the connections (`lorawan-devices`), under the system's bar: each with
/// its model, its connection, when it was last heard and how well, and its battery. The picker
/// over the list keeps one connection's, the system's search filters, and the menu sorts and
/// groups as the frontend's table does. A device opens its page, or a sheet with what the network
/// knows of it when no integration has set it up.
struct LoRaWANDevicesPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @StateObject private var model = LoRaWANPanelModel()
    /// The connection whose devices are listed; `nil` for all of them.
    @State private var connection: String?
    @State private var search = ""
    @State private var arrangement: TableArrangement<Column>
    @State private var shown: LoRaWANDevice?

    private enum Column: CaseIterable {
        case device
        case connection
        case lastUplink
        case rssi
        case battery
    }

    /// - Parameters:
    ///   - connection: the connection the list opens on (`?connection=`); `nil` for all.
    ///   - isGroupedByConnection: whether it opens grouped by them (`?group=connection`).
    init(host: Host, connection: String? = nil, isGroupedByConnection: Bool = false) {
        self.host = host
        _connection = State(initialValue: connection)
        _arrangement = State(initialValue: TableArrangement(
            sort: .device,
            group: isGroupedByConnection ? .connection : nil
        ))
    }

    var body: some View {
        Group {
            if model.isLoading {
                DashboardSystemLoadingView(failure: nil)
                    .haInsetListPage()
            } else {
                // The times say how long ago it was, on a network that may say nothing for hours.
                TimelineView(.periodic(from: .now, by: 30)) { timeline in
                    HAInsetList {
                        if model.hasFailed {
                            LoRaWANLoadFailure(
                                message: FrontendStrings.uiPanelConfigLorawanOverviewLoadError,
                                retry: model.retry
                            )
                        }
                        if let network = model.network {
                            let labels = network.connectionLabels
                            if !network.connections.isEmpty {
                                Picker(FrontendStrings.uiPanelConfigLorawanConnection, selection: $connection) {
                                    Text(FrontendStrings.uiPanelConfigLorawanAllConnections)
                                        .tag(String?.none)
                                    ForEach(network.connections) { connection in
                                        Text(labels[connection.id] ?? connection.title)
                                            .tag(Optional(connection.id))
                                    }
                                }
                            }
                            let groups = groups(of: network, labels: labels)
                            if groups.isEmpty {
                                Section {
                                    Text(FrontendStrings.uiPanelConfigLorawanNoDevices)
                                        .haTextStyle(.secondary)
                                }
                            }
                            ForEach(groups) { group in
                                Section {
                                    ForEach(group.rows) { device in
                                        LoRaWANDeviceRow(
                                            device: device,
                                            domain: model.domains[device],
                                            description: description(of: device, labels: labels),
                                            trailing: trailing(device, now: now ?? timeline.date),
                                            showsPower: true,
                                            action: { shown = device }
                                        )
                                    }
                                } header: {
                                    if let title = group.title {
                                        Text(title)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .searchable(text: $search, prompt: FrontendStrings.uiPanelConfigLorawanSearch)
        .navigationTitle(FrontendStrings.uiPanelConfigLorawanDevices)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                DashboardTableMenu(
                    arrangement: $arrangement,
                    sortable: Column.allCases,
                    groupable: [.connection],
                    title: title(of:)
                )
            }
        }
        .lorawanDevice($shown, model: model, host: host)
        .task(id: model.attempt) {
            await model.follow(on: host)
        }
        .task {
            await model.loadDomains(on: host)
        }
    }

    private func groups(of network: LoRaWANNetwork, labels: [String: String]) -> [TableGroup<LoRaWANDevice>] {
        let text = search.trimmingCharacters(in: .whitespaces)
        let devices = network.devices(of: connection).filter { device in
            text.isEmpty || [device.name, device.identity, device.devEUI, labels[device.connection.id] ?? ""]
                .contains { $0.localizedCaseInsensitiveContains(text) }
        }
        return arrangement.groups(of: devices) { value(of: $0, in: $1, labels: labels) }
    }

    private func title(of column: Column) -> String {
        switch column {
        case .device: FrontendStrings.uiPanelConfigLorawanDevice
        case .connection: FrontendStrings.uiPanelConfigLorawanConnection
        case .lastUplink: FrontendStrings.uiPanelConfigLorawanLastUplink
        case .rssi: FrontendStrings.uiPanelConfigLorawanRssi
        case .battery: FrontendStrings.uiPanelConfigLorawanBattery
        }
    }

    private func value(of device: LoRaWANDevice, in column: Column, labels: [String: String]) -> TableValue? {
        switch column {
        case .device: .text(device.name)
        case .connection: .text(labels[device.connection.id] ?? device.connection.title)
        case .lastUplink: device.lastUplink.map { .number($0.timeIntervalSince1970) }
        case .rssi: device.strongestReception?.rssi.map { .number($0) }
        case .battery: device.batteryLevel.map { .number($0) }
        }
    }

    /// Its model, and its connection unless what is around the row says it.
    private func description(of device: LoRaWANDevice, labels: [String: String]) -> String {
        let connection = arrangement.group == .connection || connection != nil
            ? nil
            : labels[device.connection.id]
        // One that says nothing of itself is called by its DevEUI already.
        let identity = device.identity == device.name ? nil : device.identity
        return [identity, connection].compactMap { $0 }.joined(separator: "\n")
    }

    private func trailing(_ device: LoRaWANDevice, now: Date) -> [String] {
        [
            LoRaWANWords.time(device.lastUplink, now: now, locale: locale),
            device.strongestReception.map { LoRaWANSignalUnit.decibelMilliwatts.text($0.rssi) },
        ].compactMap { $0 }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        LoRaWANDevicesPage(host: host)
    }
    .environmentObject(host.context)
    .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
}
