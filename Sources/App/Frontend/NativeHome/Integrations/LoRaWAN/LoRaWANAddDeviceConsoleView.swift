import HADashboardPanelsKit
import Shared
import SwiftUI

/// The last step of adding a device: that it is done in the network server's own console, with
/// the link that opens it, or that the connection does not say where that is.
struct LoRaWANAddDeviceConsoleView: View {
    let connection: LoRaWANConnection

    var body: some View {
        HAInsetList {
            Section(connection.title) {
                Text(
                    connection.configurationURL == nil
                        ? FrontendStrings.uiPanelConfigLorawanAddDeviceDialogNoConsole
                        : FrontendStrings.uiPanelConfigLorawanAddDeviceDialogInstructions
                )
                .haTextStyle(.primary)
                if let url = connection.configurationURL {
                    Link(destination: url) {
                        Label(
                            FrontendStrings.uiPanelConfigLorawanAddDeviceDialogOpenConsole,
                            systemSymbol: .arrowUpRightSquare
                        )
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigLorawanAddDevice)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        LoRaWANAddDeviceConsoleView(connection: LoRaWANConnection(
            id: "1",
            domain: "chirpstack",
            title: "Farm ChirpStack",
            configurationURL: URL(string: "https://chirpstack.example.com")
        ))
    }
}
