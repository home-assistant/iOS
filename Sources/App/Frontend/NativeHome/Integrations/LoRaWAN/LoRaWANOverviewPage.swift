import HADashboardPanelsKit
import Shared
import SwiftUI

/// The LoRaWAN panel (`lorawan-overview`), drawn the way the system's list is: how many connections
/// and devices there are, and the ways to the map, the devices and the connections. The bar's button
/// says how a device is added.
struct LoRaWANOverviewPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    @StateObject private var model = LoRaWANPanelModel()
    @State private var isAddingDevice = false

    init(host: Host) {
        self.host = host
    }

    private var connections: [LoRaWANConnection] {
        model.network?.connections ?? []
    }

    var body: some View {
        Group {
            if model.isLoading {
                DashboardSystemLoadingView(failure: nil)
                    .haInsetListPage()
            } else {
                HAInsetList {
                    if model.hasFailed {
                        LoRaWANLoadFailure(
                            message: FrontendStrings.uiPanelConfigLorawanOverviewLoadError,
                            retry: model.retry
                        )
                    }
                    if let network = model.network {
                        let connectionCount = LoRaWANWords.connections(network.connections.count)
                        let deviceCount = LoRaWANWords.devices(network.devices.count)
                        Section {
                            IntegrationStatusLabel(
                                level: network.connections.isEmpty ? .offline : .online,
                                status: connectionCount,
                                detail: deviceCount,
                                domain: "lorawan"
                            )
                        }
                        Section(FrontendStrings.uiPanelConfigLorawanOverviewNetwork) {
                            DashboardConfigNavigationRow(
                                path: LoRaWANRoute.topology.address,
                                title: FrontendStrings.uiPanelConfigLorawanOverviewShowMap,
                                icon: .vectorPolylineIcon
                            ) {
                                host.presentUnavailable(FrontendStrings.uiPanelConfigLorawanOverviewShowMap)
                            }
                            DashboardConfigNavigationRow(
                                path: LoRaWANRoute.devices(connection: nil, isGroupedByConnection: true).address,
                                title: deviceCount,
                                icon: .devicesIcon
                            ) {
                                host.presentUnavailable(deviceCount)
                            }
                            DashboardConfigNavigationRow(
                                path: LoRaWANRoute.connections.address,
                                title: connectionCount,
                                icon: .lanConnectIcon
                            ) {
                                host.presentUnavailable(connectionCount)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigLorawanTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isAddingDevice = true
                } label: {
                    Label(FrontendStrings.uiPanelConfigLorawanAddDevice, systemSymbol: .plus)
                }
                .disabled(connections.isEmpty)
            }
        }
        .sheet(isPresented: $isAddingDevice) {
            NavigationStack {
                LoRaWANAddDeviceView(connections: connections)
            }
            .modifier(host.surroundings())
        }
        .task(id: model.attempt) {
            await model.follow(on: host)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        LoRaWANOverviewPage(host: host)
    }
    .environmentObject(host.context)
}
