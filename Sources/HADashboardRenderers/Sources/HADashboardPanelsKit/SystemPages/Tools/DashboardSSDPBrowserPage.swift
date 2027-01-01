import HADashboardUIKit
import SwiftUI

/// The SSDP browser (`ssdp-config-panel`), drawn the way the app's settings are: the devices
/// discovered over SSDP/UPnP, by search target, each with its name and the address of its
/// description, narrowed by the search. It follows the server for as long as it is shown. A
/// device opens its discovery information in a sheet. The menu sorts them, and groups them by the
/// address of their description.
public struct DashboardSSDPBrowserPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var list = DiscoveryList<SSDPDiscovery>()
    @State private var search: String
    @State private var shown: SSDPDiscovery?
    @State private var arrangement = TableArrangement(sort: Column.searchTarget)

    private enum Column {
        case name
        case searchTarget
        case location
    }

    public init(host: Host, query: SystemPagesQuery = SystemPagesQuery()) {
        self.host = host
        self._search = State(initialValue: query["search"] ?? "")
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    public var body: some View {
        let groups = arrangement.groups(
            of: list.items.filter { DiscoverySearch.matches(search, in: $0.searchText) },
            value: value(of:in:)
        )
        HAInsetList {
            if groups.isEmpty {
                Section {
                    Text(strings.ssdpNoDevices)
                        .haTextStyle(.secondary)
                }
            }
            ForEach(groups) { group in
                Section {
                    ForEach(group.rows) { device in
                        row(device)
                    }
                } header: {
                    if arrangement.group != nil {
                        Text(group.title ?? panelStrings.config.ungrouped)
                            .textCase(nil)
                    }
                }
            }
        }
        .searchable(text: $search, prompt: Text(strings.search))
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .navigationTitle(strings.ssdpTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                DashboardTableMenu(
                    arrangement: $arrangement,
                    sortable: [.name, .searchTarget, .location],
                    groupable: [.location],
                    title: title(of:)
                )
            }
        }
        .sheet(item: $shown) { device in
            NavigationStack {
                DashboardSSDPDiscoveryView(device: device)
            }
            .modifier(host.surroundings())
        }
        .task {
            for await message in host.systemPagesEvents(.ssdpDiscovery) {
                list.apply(message)
            }
        }
    }

    private func row(_ device: SSDPDiscovery) -> some View {
        Button {
            shown = device
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(device.name)
                    .haTextStyle(.primary)
                Text(device.searchTarget)
                    .haFont(.footnote.monospaced())
                    .haTextStyle(.secondary)
                if let location = device.location {
                    Text(location)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func title(of column: Column) -> String {
        switch column {
        case .name: strings.ssdpName
        case .searchTarget: strings.ssdpSearchTarget
        case .location: strings.ssdpLocation
        }
    }

    private func value(of device: SSDPDiscovery, in column: Column) -> TableValue? {
        switch column {
        case .name: .text(device.name)
        case .searchTarget: .text(device.searchTarget)
        case .location: device.location.map { .text($0) }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardSSDPBrowserPage(host: DashboardSystemPagesPreviewHost())
    }
}
