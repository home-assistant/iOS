import HADashboardPanelsKit
import Shared
import SwiftUI

/// The network servers the home is connected to (`lorawan-connections`), each leading to its
/// devices.
struct LoRaWANConnectionsPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    @StateObject private var model = LoRaWANPanelModel()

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
                HAInsetList {
                    if model.hasFailed {
                        LoRaWANLoadFailure(
                            message: FrontendStrings.uiPanelConfigLorawanOverviewLoadError,
                            retry: model.retry
                        )
                    }
                    if let network = model.network {
                        ForEach(network.connections) { connection in
                            IntegrationBrandLinkRow(
                                path: LoRaWANRoute.devices(connection: connection.id, isGroupedByConnection: false)
                                    .address,
                                title: connection.title,
                                description: LoRaWANWords.devices(network.devices(of: connection.id).count),
                                onUnavailable: { host.presentUnavailable(connection.title) },
                                icon: { DashboardIntegrationIcon(domain: connection.domain, size: 24) }
                            )
                        }
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigLorawanOverviewConnections)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: model.attempt) {
            await model.follow(on: host)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        LoRaWANConnectionsPage(host: host)
    }
    .environmentObject(host.context)
}
