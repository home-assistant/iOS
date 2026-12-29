import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that rebuilds one Z-Wave device's routes (`dialog-zwave_js-rebuild-node-routes`), in
/// a sheet with a navigation stack of its own: what it does and the warning about the traffic it
/// makes, the button that starts it, then that it is under way, and whether it completed or
/// failed (with the server's reason and where to look). While the whole network's routes are
/// being rebuilt it says so instead, and offers nothing.
struct ZWaveJSRebuildNodeRoutesSheet<Host: DashboardIntegrationsHost>: View {
    private enum Status {
        case idle
        case started
        case failed
        case finished
        case networkRebuilding
    }

    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var status = Status.idle
    @State private var error: String?

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    private var name: String {
        host.context.hass.devices[deviceId]?.displayName ?? ""
    }

    var body: some View {
        IntegrationPageScroll {
            switch status {
            case .idle:
                Text(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesIntroduction,
                    ["device": name]
                ))
                Text(FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesTrafficWarning)
                    .italic()
            case .started:
                HAProgressBar(label: FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesInProgress,
                    ["device": name]
                ))
                Text(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesInProgress,
                    ["device": name]
                ))
                .bold()
            case .failed:
                HAAlertView(
                    [
                        FrontendStrings
                            .format(
                                FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesRebuildingRoutesFailed,
                                ["device": name]
                            ),
                        error,
                    ].compactMap { $0 }
                        .joined(separator: "\n"),
                    alertType: .error
                )
                Text(FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesRebuildingRoutesFailedCheckLogs)
            case .finished:
                HAAlertView(
                    FrontendStrings
                        .format(
                            FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesRebuildingRoutesComplete,
                            ["device": name]
                        ),
                    alertType: .success
                )
            case .networkRebuilding:
                HAAlertView(
                    FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesRoutesRebuildInProgress,
                    alertType: .warning
                )
            }
        }
        .dashboardBottomButtons {
            if status == .idle {
                Button {
                    Task {
                        await start()
                    }
                } label: {
                    Text(FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesStartRebuildingRoutes)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task {
            if case let .success(value) = await host.integrations(.zwaveJS(.networkStatusOfDevice(deviceId: deviceId))),
               ZWaveJSNetwork(value: value).controller.isRebuildingRoutes {
                status = .networkRebuilding
            }
        }
    }

    /// The server answers whether the routes were rebuilt.
    private func start() async {
        status = .started
        switch await host.integrations(.zwaveJS(.rebuildNodeRoutes(deviceId: deviceId))) {
        case let .success(value):
            status = value.boolValue == true ? .finished : .failed
        case let .failure(failure):
            error = failure.message
            status = .failed
        }
    }
}

#Preview {
    NavigationStack {
        ZWaveJSRebuildNodeRoutesSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "zwave-5")
    }
}
