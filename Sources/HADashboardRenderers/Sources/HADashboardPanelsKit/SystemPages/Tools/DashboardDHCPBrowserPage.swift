import HADashboardUIKit
import SwiftUI

/// The DHCP browser (`dhcp-config-panel`), drawn the way the app's settings are: the devices seen
/// on the network by DHCP and its kin, by MAC address, each with its hostname and IP address,
/// narrowed by the search. It follows the server for as long as it is shown. A link's
/// `mac_address` opens it on that device, as the frontend does: searched for, in capitals.
public struct DashboardDHCPBrowserPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var list = DiscoveryList<DHCPDiscovery>()
    @State private var search: String

    public init(host: Host, query: SystemPagesQuery = SystemPagesQuery()) {
        self.host = host
        self._search = State(initialValue: query["mac_address"]?.uppercased() ?? query["search"] ?? "")
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    public var body: some View {
        let devices = list.items
            .filter { DiscoverySearch.matches(search, in: $0.searchText) }
            .sorted { $0.macAddress < $1.macAddress }
        HAInsetList {
            Section {
                if devices.isEmpty {
                    Text(strings.dhcpNoDevices)
                        .haTextStyle(.secondary)
                }
                ForEach(devices) { device in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(device.macAddress)
                            .haFont(.subheadline.monospaced())
                        HStack {
                            Text(device.hostname)
                            Spacer(minLength: 8)
                            Text(device.ipAddress)
                        }
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                    }
                    .textSelection(.enabled)
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .searchable(text: $search, prompt: Text(strings.search))
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .navigationTitle(strings.dhcpTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            for await message in host.systemPagesEvents(.dhcpDiscovery) {
                list.apply(message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardDHCPBrowserPage(host: DashboardSystemPagesPreviewHost())
    }
}
