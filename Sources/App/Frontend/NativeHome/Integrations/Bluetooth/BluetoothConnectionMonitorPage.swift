import HADashboardPanelsKit
import Shared
import SwiftUI

/// The connection monitor (`bluetooth-connection-monitor`), under the system's bar: the devices
/// that hold a connection slot, grouped by the scanner they are connected through as the
/// frontend's table is by default, each with the name it advertises and the device the registry
/// has for it. The system's search filters by what the table's columns say, and opens on a
/// scanner's address when the page was reached from that scanner.
struct BluetoothConnectionMonitorPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var allStrings
    @ObservedObject private var host: Host
    @StateObject private var model = BluetoothPanelModel()
    @State private var search: String

    /// - Parameter source: what the table is searched for when the page opens (`?source=`).
    init(host: Host, source: String? = nil) {
        self.host = host
        _search = State(initialValue: source ?? "")
    }

    private struct SourceGroup: Identifiable {
        let id: String
        let name: String
        let rows: [BluetoothConnectionRow]
    }

    private func sourceName(_ source: String) -> String {
        model.sourceName(of: source) { host.context.hass.area($0)?.name }
    }

    /// The name the address advertises, or the address.
    private func name(of address: String) -> String {
        model.advertisements[address].map(\.name).flatMap { $0.isEmpty ? nil : $0 } ?? address
    }

    private var groups: [SourceGroup] {
        let text = search.trimmingCharacters(in: .whitespaces).lowercased()
        let rows = BluetoothConnectionRow.rows(from: model.allocations).filter { row in
            guard !text.isEmpty else {
                return true
            }
            return [
                row.address, name(of: row.address), model.deviceName(of: row.address) ?? "",
                sourceName(row.source), row.source,
            ].contains { $0.lowercased().contains(text) }
        }
        return Dictionary(grouping: rows, by: \.source)
            .map { SourceGroup(id: $0.key, name: sourceName($0.key), rows: $0.value.sorted { $0.address < $1.address })
            }
            .sorted { ($0.name, $0.id) < ($1.name, $1.id) }
    }

    var body: some View {
        let groups = groups
        ScrollView {
            LazyVStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if groups.isEmpty {
                    HAEmptyStateView(
                        icon: .linkVariantIcon,
                        description: FrontendStrings.uiPanelConfigBluetoothNoConnections
                    )
                }
                ForEach(groups) { group in
                    HAGroupedList(header: group.name) {
                        ForEach(group.rows) { row in
                            BluetoothMonitorRow(
                                address: row.address,
                                name: name(of: row.address),
                                device: model.deviceName(of: row.address)
                            )
                        }
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .searchable(text: $search, prompt: allStrings.search)
        .navigationTitle(FrontendStrings.uiPanelConfigBluetoothNavigationConnections)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await model.loadDevices(on: host)
        }
        .task {
            await model.followScanners(on: host)
        }
        .task {
            await model.followAdvertisements(on: host)
        }
        .task {
            await model.followAllocations(on: host)
        }
    }
}

#Preview {
    NavigationStack {
        BluetoothConnectionMonitorPage(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
