import HADashboardUIKit
import SwiftUI

/// The devices the integrations discovered, as the integrations page lists them under
/// "Discovered" (`ha-config-flow-card`), drawn the way the app's settings are: each with its
/// integration's icon, an Add button, and Ignore where the device can be ignored. It follows the
/// flows as they come and go.
public struct DashboardDiscoveredDevicesPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host
    @State private var page: DiscoveredDevicesPage?
    @State private var error: String?
    @State private var flow: DataEntryFlowStart?

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            if let page {
                list(page)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(strings.discoveredTitle)
        .navigationBarTitleDisplayMode(.large)
        // Again whenever a device is discovered or set up.
        .task(id: host.discoveredFlowIds) {
            page = await host.discoveredDevices()
        }
        .alert(
            strings.errorLabel,
            isPresented: Binding(get: { error != nil }, set: {
                if !$0 {
                    error = nil
                }
            }),
            presenting: error
        ) { _ in
            Button(strings.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    private func list(_ page: DiscoveredDevicesPage) -> some View {
        HAInsetList {
            Section {
                if page.rows.isEmpty {
                    Text(strings.discoveredNone)
                        .haTextStyle(.secondary)
                }
                ForEach(page.rows) { row in
                    rowView(row)
                }
            }
        }
        .dashboardDataEntryFlow(host: host, start: $flow) { _ in
            Task { self.page = await host.discoveredDevices() }
        }
    }

    private func rowView(_ row: DiscoveredDeviceRow) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            DashboardIntegrationIcon(domain: row.flow.handler)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.title)
                Text(row.integration)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
            }
            .lineLimit(2)
            Spacer(minLength: .zero)
            Button(strings.discoveredAdd) {
                // The flow that found the device goes on to set it up.
                flow = .resume(type: .configFlow, flowId: row.flow.flowId, handler: row.flow.handler)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
        }
        .swipeActions(edge: .trailing) {
            if row.flow.canBeIgnored {
                Button(strings.discoveredIgnore) {
                    ignore(row)
                }
                .tint(Color(uiColor: .systemGray))
            }
        }
        .contextMenu {
            if let url = row.flow.configurationURL {
                Link(destination: url) {
                    Label(strings.discoveredOpenConfigurationUrl, systemSymbol: .gearshape)
                }
            }
            if row.flow.canBeIgnored {
                Button {
                    ignore(row)
                } label: {
                    Label(strings.discoveredIgnore, systemSymbol: .eyeSlash)
                }
            }
        }
    }

    private func ignore(_ row: DiscoveredDeviceRow) {
        Task {
            error = await host.ignore(row)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardDiscoveredDevicesPage(host: DashboardPanelsPreviewHost())
    }
}
