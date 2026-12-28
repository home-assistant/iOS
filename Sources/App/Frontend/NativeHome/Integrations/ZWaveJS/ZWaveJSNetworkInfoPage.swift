import HADashboardPanelsKit
import SwiftUI

/// The network information page of a Z-Wave network (`zwave_js-network-info-page`): its home id,
/// its radio region, the driver's and the server's versions, and where the server is.
struct ZWaveJSNetworkInfoPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    private let entryId: String
    @State private var state = DashboardSystemLoadState<ZWaveJSNetwork>.loading

    init(host: Host, entryId: String) {
        self.host = host
        self.entryId = entryId
    }

    private var strings: DashboardZWaveJSStrings {
        integrationsStrings.zwaveJS
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(network):
                IntegrationPageScroll {
                    HAGroupedList {
                        HAListItemValue(
                            label: strings.dashboardHomeId,
                            value: network.controller.homeId.map(ZWaveJSHomeId.hex) ?? ""
                        )
                        HAListItemValue(
                            label: strings.dashboardRfRegion,
                            value: strings.rfRegion(network.controller.rfRegion)
                        )
                        HAListItemValue(label: strings.dashboardDriverVersion, value: network.client.driverVersion)
                        HAListItemValue(label: strings.dashboardServerVersion, value: network.client.serverVersion)
                        HAListItemValue(label: strings.dashboardServerUrl, value: network.client.serverURL)
                    }
                }
            }
        }
        .navigationTitle(strings.dashboardNetworkInfoTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            switch await host.integrations(.zwaveJS(.networkStatus(entryId: entryId))) {
            case let .success(value):
                state = .loaded(ZWaveJSNetwork(value: value))
            case let .failure(failure):
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ZWaveJSNetworkInfoPage(
            host: DashboardIntegrationsPreviewFixtures.host(),
            entryId: DashboardZWaveJSPreviewFixtures.entryId
        )
    }
}
