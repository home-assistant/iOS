import HADashboardUIKit
import SwiftUI

/// The Zeroconf browser (`zeroconf-config-panel`), drawn the way the app's settings are: the
/// services discovered over mDNS, by name, each with its type, addresses and port, narrowed by
/// the search. It follows the server for as long as it is shown. A service opens its discovery
/// information in a sheet. The menu sorts them, and groups them by type.
public struct DashboardZeroconfBrowserPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var list = DiscoveryList<ZeroconfDiscovery>()
    @State private var search: String
    @State private var shown: ZeroconfDiscovery?
    @State private var arrangement = TableArrangement(sort: Column.name)

    private enum Column {
        case name
        case type
        case port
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
                    Text(strings.zeroconfNoDevices)
                        .haTextStyle(.secondary)
                }
            }
            ForEach(groups) { group in
                Section {
                    ForEach(group.rows) { service in
                        row(service)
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
        .navigationTitle(strings.zeroconfTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                DashboardTableMenu(
                    arrangement: $arrangement,
                    sortable: [.name, .type, .port],
                    groupable: [.type],
                    title: title(of:)
                )
            }
        }
        .sheet(item: $shown) { service in
            NavigationStack {
                DashboardZeroconfDiscoveryView(service: service)
            }
            .modifier(host.surroundings())
        }
        .task {
            for await message in host.systemPagesEvents(.zeroconfDiscovery) {
                list.apply(message)
            }
        }
    }

    private func row(_ service: ZeroconfDiscovery) -> some View {
        Button {
            shown = service
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(service.name)
                    .haTextStyle(.primary)
                Text(service.type)
                    .haFont(.footnote.monospaced())
                    .haTextStyle(.secondary)
                HStack(alignment: .firstTextBaseline) {
                    Text(service.ipAddresses.joined(separator: ", "))
                    Spacer(minLength: 8)
                    if let port = service.port {
                        Text(String(port))
                    }
                }
                .haFont(.footnote)
                .haTextStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func title(of column: Column) -> String {
        switch column {
        case .name: strings.zeroconfName
        case .type: strings.zeroconfType
        case .port: strings.zeroconfPort
        }
    }

    private func value(of service: ZeroconfDiscovery, in column: Column) -> TableValue? {
        switch column {
        case .name: .text(service.name)
        case .type: .text(service.type)
        case .port: service.port.map { .number(Double($0)) }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardZeroconfBrowserPage(host: DashboardSystemPagesPreviewHost())
    }
}
