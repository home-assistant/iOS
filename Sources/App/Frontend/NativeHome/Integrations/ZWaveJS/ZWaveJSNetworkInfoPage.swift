import HADashboardPanelsKit
import Shared
import SwiftUI

/// The network information page of a Z-Wave network (`zwave_js-network-info-page`): its home id,
/// its radio region, the driver's and the server's versions, and where the server is.
struct ZWaveJSNetworkInfoPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let entryId: String
    @State private var state = DashboardSystemLoadState<ZWaveJSNetwork>.loading

    init(host: Host, entryId: String) {
        self.host = host
        self.entryId = entryId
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
                            label: FrontendStrings.uiPanelConfigZwaveJsDashboardHomeId,
                            value: network.controller.homeId.map(ZWaveJSHomeId.hex) ?? ""
                        )
                        HAListItemValue(
                            label: FrontendStrings.uiPanelConfigZwaveJsDashboardRfRegion,
                            value: ZWaveJSWords.rfRegion(network.controller.rfRegion)
                        )
                        HAListItemValue(
                            label: FrontendStrings.uiPanelConfigZwaveJsDashboardDriverVersion,
                            value: network.client.driverVersion
                        )
                        HAListItemValue(
                            label: FrontendStrings.uiPanelConfigZwaveJsDashboardServerVersion,
                            value: network.client.serverVersion
                        )
                        HAListItemValue(
                            label: FrontendStrings.uiPanelConfigZwaveJsDashboardServerUrl,
                            value: network.client.serverURL
                        )
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsDashboardNetworkInfoTitle)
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
