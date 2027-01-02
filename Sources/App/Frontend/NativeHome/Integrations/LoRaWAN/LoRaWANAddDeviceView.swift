import HADashboardPanelsKit
import Shared
import SwiftUI

/// How a device is added (`dialog-lorawan-add-device`), in a sheet under the system's bar: the
/// connection it is for, then the way to that network server's own console, where devices are
/// registered.
struct LoRaWANAddDeviceView: View {
    let connections: [LoRaWANConnection]

    var body: some View {
        HAInsetList {
            ForEach(connections) { connection in
                NavigationLink {
                    LoRaWANAddDeviceConsoleView(connection: connection)
                } label: {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        DashboardIntegrationIcon(domain: connection.domain, size: 32)
                        Text(connection.title)
                            .haTextStyle(.primary)
                    }
                    .haThemedFont()
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigLorawanAddDeviceDialogChooseConnection)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }
}

#Preview {
    NavigationStack {
        LoRaWANAddDeviceView(connections: LoRaWANNetwork(value: DashboardLoRaWANPreviewServer.network).connections)
    }
}
