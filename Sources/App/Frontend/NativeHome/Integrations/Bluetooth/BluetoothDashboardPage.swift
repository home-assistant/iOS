import HADashboardPanelsKit
import Shared
import SwiftUI

/// The Bluetooth dashboard (`bluetooth-config-dashboard`), under the system's bar: whether the
/// network is up and how many connection slots are in use, then "My network" with the way to its
/// map and a row each for the adapters, the connections and the advertisements, each saying how
/// many there are. What cannot be read is said in an alert that offers to try again.
struct BluetoothDashboardPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardConfigDestination) private var destination
    @ObservedObject private var host: Host
    @StateObject private var model = BluetoothPanelModel()
    @State private var isMapPushed = false

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        let summary = model.summary
        IntegrationPageScroll {
            if let error = model.entriesError {
                HAAlertView(alertType: .error) {
                    Text(error)
                } action: {
                    Button(FrontendStrings.uiCommonRetry) {
                        Task {
                            await loadEntries()
                        }
                    }
                    .buttonStyle(.haCompact(appearance: .plain))
                }
            } else {
                BluetoothStatusCard(summary: summary, isLoading: summary.adapterCount == nil)
            }
            HStack {
                Text(FrontendStrings.uiPanelConfigBluetoothMyNetwork)
                    .haFont(.title2)
                Spacer(minLength: DesignSystem.Spaces.one)
                Button {
                    if destination(BluetoothRoute.visualization.address) != nil {
                        isMapPushed = true
                    } else {
                        host.presentUnavailable(FrontendStrings.uiPanelConfigBluetoothNavigationVisualization)
                    }
                } label: {
                    Label {
                        Text(FrontendStrings.uiPanelConfigBluetoothShowMap)
                    } icon: {
                        MaterialDesignIconsImage(icon: .vectorPolylineIcon, size: 18)
                    }
                }
                .buttonStyle(.haCompact())
            }
            HAGroupedList {
                IntegrationLinkRow(
                    path: BluetoothRoute.adapterInfo.address,
                    headline: summary.adapterCount.map({ FrontendStrings.format(
                        FrontendStrings.uiPanelConfigBluetoothAdaptersCount,
                        ["count": $0]
                    ) }) ?? FrontendStrings.uiPanelConfigBluetoothAdapterInfoTitle,
                    icon: .accessPointIcon,
                    onUnavailable: { host.presentUnavailable(FrontendStrings.uiPanelConfigBluetoothAdapterInfoTitle) }
                )
                IntegrationLinkRow(
                    path: BluetoothRoute.connectionMonitor(source: nil).address,
                    headline: FrontendStrings.format(
                        FrontendStrings.uiPanelConfigBluetoothConnectionsCount,
                        ["count": summary.usedSlots]
                    ),
                    icon: .linkVariantIcon,
                    onUnavailable: {
                        host.presentUnavailable(FrontendStrings.uiPanelConfigBluetoothNavigationConnections)
                    }
                )
                IntegrationLinkRow(
                    path: BluetoothRoute.advertisementMonitor(address: nil).address,
                    headline: FrontendStrings.format(
                        FrontendStrings.uiPanelConfigBluetoothAdvertisementsCount,
                        ["count": model.advertisements.list.count]
                    ),
                    icon: .broadcastIcon,
                    onUnavailable: {
                        host.presentUnavailable(FrontendStrings.uiPanelConfigBluetoothNavigationAdvertisements)
                    }
                )
            }
        }
        .navigationDestination(isPresented: $isMapPushed) {
            destination(BluetoothRoute.visualization.address)
        }
        .navigationTitle(FrontendStrings.uiPanelConfigBluetoothTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadEntries()
        }
        .task {
            await model.loadDevices(on: host)
        }
        .task {
            await model.followAllocations(on: host)
        }
        .task {
            await model.followScannerStates(on: host)
        }
        .task {
            await model.followAdvertisements(on: host)
        }
    }

    private func loadEntries() async {
        await model.loadEntries(domain: "bluetooth", on: host, unknownError: FrontendStrings.uiCommonUnknownError)
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        BluetoothDashboardPage(host: host)
    }
    .integrationsDestination(host: host)
}
