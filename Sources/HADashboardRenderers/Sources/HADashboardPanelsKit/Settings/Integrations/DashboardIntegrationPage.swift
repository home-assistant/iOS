import HADashboardUIKit
import SwiftUI

/// An integration's page of Home Assistant's settings (`ha-config-integration-page`), drawn the
/// way the app's settings are: each of its entries with its state, the devices it provides and
/// its entities, the entries that need attention first.
///
/// Adding an entry and changing one's options are flows of the server's, which have no native
/// version: the page offers neither.
public struct DashboardIntegrationPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dashboardIntegrationElements) private var elements
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    private let domain: String
    @State private var registries: ConfigRegistries?
    @State private var hasFailed = false

    public init(host: Host, domain: String) {
        self.host = host
        self.domain = domain
    }

    public var body: some View {
        Group {
            if let registries {
                list(registries)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(context.presenter.integrationName(domain))
        .navigationBarTitleDisplayMode(.large)
        .task(id: domain) {
            await load()
        }
    }

    private func list(_ registries: ConfigRegistries) -> some View {
        let entries = registries.configEntries
            .filter { $0.domain == domain }
            .sorted { lhs, rhs in
                // The entries that need attention first, then by title.
                if lhs.state.isError != rhs.state.isError {
                    return lhs.state.isError
                }
                return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
            }
        return HAInsetList {
            Section {
                HStack {
                    Spacer()
                    DashboardIntegrationIcon(domain: domain, size: 80)
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }
            if let panel = elements.integrationPage(domain, entries) {
                panel
            }
            if entries.isEmpty {
                Section(strings.config.integrationEntries) {
                    DashboardConfigEmptyRow(text: strings.config.integrationNoEntries)
                }
            }
            if entries.count > 1 {
                // With a single entry, its own section says the same.
                DashboardIntegrationTotalsSection(host: host, domain: domain, registries: registries)
            }
            ForEach(entries) { entry in
                DashboardConfigEntrySection(host: host, entry: entry, registries: registries)
            }
        }
        .refreshable {
            await load()
        }
    }

    private func load() async {
        let loaded = await ConfigRegistries.load(from: host)
        hasFailed = loaded == nil
        registries = loaded ?? registries
    }
}

#Preview {
    NavigationStack {
        DashboardIntegrationPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            domain: "zha"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
