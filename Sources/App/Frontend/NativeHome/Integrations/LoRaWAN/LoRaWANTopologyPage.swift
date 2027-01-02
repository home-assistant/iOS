import HADashboardPanelsKit
import Shared
import SwiftUI

/// The network's map (`lorawan-topology`) as a list a phone can read: each connection, then its
/// gateways with the devices each of them heard on their last uplink, and how well. A connection
/// opens its integration's entry, a device its page or what the network knows of it; the
/// system's search keeps the branches that match.
struct LoRaWANTopologyPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @StateObject private var model = LoRaWANPanelModel()
    @State private var search = ""
    @State private var shown: LoRaWANDevice?

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        Group {
            if model.isLoading {
                DashboardSystemLoadingView(failure: nil)
                    .haInsetListPage()
            } else if let network = model.network, network.connections.isEmpty, !model.hasFailed {
                LoRaWANNoConnectionsView()
            } else {
                // The times say how long ago it was, on a network that may say nothing for hours.
                TimelineView(.periodic(from: .now, by: 30)) { timeline in
                    HAInsetList {
                        if model.hasFailed {
                            LoRaWANLoadFailure(
                                message: FrontendStrings.uiPanelConfigLorawanTopologyLoadError,
                                retry: model.retry
                            )
                        }
                        if let network = model.network {
                            ForEach(LoRaWANTopology(network).branches(matching: search)) { branch in
                                Section {
                                    switch branch.node.kind {
                                    case .connection:
                                        IntegrationBrandLinkRow(
                                            path: branch.node.connection.entryAddress,
                                            title: branch.node.name,
                                            description: FrontendStrings.uiPanelConfigLorawanConnection,
                                            onUnavailable: { host.presentUnavailable(branch.node.name) },
                                            icon: { DashboardIntegrationIcon(
                                                domain: branch.node.connection.domain,
                                                size: 24
                                            ) }
                                        )
                                    case .gateway:
                                        HStack(spacing: .zero) {
                                            MaterialDesignIconsImage(icon: .routerWirelessIcon, size: 24)
                                                .foregroundStyle(Color.haPrimary)
                                                .frame(width: 40, alignment: .leading)
                                                .accessibilityHidden(true)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(branch.node.name)
                                                    .haTextStyle(.primary)
                                                Text(
                                                    "\(FrontendStrings.uiPanelConfigLorawanGateway) · \(branch.node.connection.title)"
                                                )
                                                .haFont(.footnote)
                                                .haTextStyle(.secondary)
                                            }
                                        }
                                        .haThemedFont()
                                        .accessibilityElement(children: .combine)
                                    case .device:
                                        EmptyView()
                                    }
                                    ForEach(branch.leaves) { leaf in
                                        LoRaWANDeviceRow(
                                            device: leaf.device,
                                            domain: model.domains[leaf.device],
                                            description: leaf.reception?.signal ?? FrontendStrings
                                                .uiPanelConfigLorawanTopologyUnobserved,
                                            trailing: [LoRaWANWords.time(
                                                leaf.device.lastUplink,
                                                now: now ?? timeline.date,
                                                locale: locale
                                            )],
                                            action: { shown = leaf.device }
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .searchable(text: $search, prompt: FrontendStrings.uiPanelConfigLorawanTopologySearch)
        .navigationTitle(FrontendStrings.uiPanelConfigLorawanTopologyTitle)
        .navigationBarTitleDisplayMode(.inline)
        .lorawanDevice($shown, model: model, host: host)
        .task(id: model.attempt) {
            await model.follow(on: host)
        }
        .task {
            await model.loadDomains(on: host)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        LoRaWANTopologyPage(host: host)
    }
    .environmentObject(host.context)
    .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
}
