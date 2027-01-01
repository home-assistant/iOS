import HADashboardPanelsKit
import Shared
import SwiftUI

/// What a page of the LoRaWAN panel shows of a home that is connected to no network server.
struct LoRaWANNoConnectionsView: View {
    var body: some View {
        HAEmptyStateView(
            icon: .lanConnectIcon,
            description: FrontendStrings.uiPanelConfigLorawanOverviewNoConnections
        ) {}
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .haInsetListPage()
    }
}

#Preview {
    LoRaWANNoConnectionsView()
}
