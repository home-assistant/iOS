import HADashboardPanelsKit
import Shared
import SwiftUI

/// The advertisement monitor (`bluetooth-advertisement-monitor`), under the system's bar: every
/// advertisement the scanners hear, as it comes, grouped by the scanner that heard it as the
/// frontend's table is by default, by address; each with its name, the device the registry has
/// for it, when it was heard and its RSSI. The system's search filters by what the table's
/// columns say, and the menu sorts and groups by them; a row opens the advertisement's data.
struct BluetoothAdvertisementMonitorPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var allStrings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @StateObject private var model = BluetoothPanelModel()
    @State private var search: String
    @State private var shown: BluetoothAdvertisement?
    @State private var arrangement = TableArrangement(sort: Column.address, group: .source)

    /// - Parameter address: what the table is searched for when the page opens (`?address=`).
    init(host: Host, address: String? = nil) {
        self.host = host
        _search = State(initialValue: address ?? "")
    }

    private enum Column {
        case address
        case name
        case device
        case source
        case updated
        case rssi
    }

    private func sourceName(_ source: String) -> String {
        model.sourceName(of: source) { host.context.hass.area($0)?.name }
    }

    private var groups: [TableGroup<BluetoothAdvertisement>] {
        let text = search.trimmingCharacters(in: .whitespaces).lowercased()
        let rows = model.advertisements.list.filter { row in
            guard !text.isEmpty else {
                return true
            }
            return [row.address, row.name, model.deviceName(of: row.address) ?? "", sourceName(row.source), row.source]
                .contains { $0.lowercased().contains(text) }
        }
        return arrangement.groups(of: rows, value: value(of:in:))
    }

    private func title(of column: Column) -> String {
        switch column {
        case .address: FrontendStrings.uiPanelConfigBluetoothAddress
        case .name: FrontendStrings.uiPanelConfigBluetoothName
        case .device: FrontendStrings.uiPanelConfigBluetoothDevice
        case .source: FrontendStrings.uiPanelConfigBluetoothSource
        case .updated: FrontendStrings.uiPanelConfigBluetoothUpdated
        case .rssi: FrontendStrings.uiPanelConfigBluetoothRssi
        }
    }

    private func value(of row: BluetoothAdvertisement, in column: Column) -> TableValue? {
        switch column {
        case .address: .text(row.address)
        case .name: .text(row.name)
        case .device: model.deviceName(of: row.address).map { .text($0) }
        case .source: .text(sourceName(row.source))
        case .updated: .number(row.date.timeIntervalSince1970)
        case .rssi: .number(Double(row.rssi))
        }
    }

    var body: some View {
        let groups = groups
        ScrollView {
            LazyVStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if groups.isEmpty {
                    HAEmptyStateView(
                        icon: .broadcastIcon,
                        description: FrontendStrings.uiPanelConfigBluetoothNoAdvertisementsFound
                    )
                }
                ForEach(groups) { group in
                    HAGroupedList(header: group.title) {
                        ForEach(group.rows) { row in
                            BluetoothMonitorRow(
                                address: row.address,
                                name: row.name,
                                device: model.deviceName(of: row.address),
                                trailing: [
                                    HARelativeTime.text(for: row.date, relativeTo: now ?? Date(), locale: locale),
                                    String(row.rssi),
                                ],
                                action: { shown = row }
                            )
                        }
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .searchable(text: $search, prompt: allStrings.search)
        .navigationTitle(FrontendStrings.uiPanelConfigBluetoothNavigationAdvertisements)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                DashboardTableMenu(
                    arrangement: $arrangement,
                    sortable: [.address, .name, .device, .source, .updated, .rssi],
                    groupable: [.source],
                    title: title(of:)
                )
            }
        }
        .sheet(item: $shown) { advertisement in
            NavigationStack {
                BluetoothDeviceInfoView(
                    host: host,
                    advertisement: advertisement,
                    deviceId: model.devicesByAddress[advertisement.address]?.id
                )
            }
            .modifier(host.surroundings())
        }
        .task {
            await model.loadDevices(on: host)
        }
        .task {
            await model.followAdvertisements(on: host)
        }
        .task {
            await model.followScanners(on: host)
        }
    }
}

#Preview {
    NavigationStack {
        BluetoothAdvertisementMonitorPage(host: DashboardIntegrationsPreviewFixtures.host())
    }
    .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
}
