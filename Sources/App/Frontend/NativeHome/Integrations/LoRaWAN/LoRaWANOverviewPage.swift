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
                        sections(network)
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

    @ViewBuilder
    private func sections(_ network: LoRaWANNetwork) -> some View {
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
            row(.topology, FrontendStrings.uiPanelConfigLorawanOverviewShowMap, icon: .vectorPolylineIcon)
            row(.devices(connection: nil, isGroupedByConnection: true), deviceCount, icon: .devicesIcon)
            row(.connections, connectionCount, icon: .lanConnectIcon)
        }
    }

    private func row(_ route: LoRaWANRoute, _ title: String, icon: MaterialDesignIcons) -> some View {
        DashboardConfigNavigationRow(path: route.address, title: title, icon: icon) {
            host.presentUnavailable(title)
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
