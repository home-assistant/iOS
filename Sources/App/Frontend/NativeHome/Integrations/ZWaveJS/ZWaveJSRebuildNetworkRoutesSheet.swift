import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that rebuilds a Z-Wave network's routes (`dialog-zwave_js-rebuild-network-routes`),
/// in a sheet with a navigation stack of its own: what it does and the warning about the traffic
/// it makes, the button that starts it, then its progress over its subscription (how many nodes
/// are pending, done, failed and skipped; it goes on when the sheet is left) with the button that
/// stops it, and how it ended. A rebuilding already under way is picked up where it is.
///
/// The frontend opens the nodes of each count in a further dialog; here the counts are a list.
struct ZWaveJSRebuildNetworkRoutesSheet<Host: DashboardIntegrationsHost>: View {
    private enum Status {
        case loading
        case ready
        case started
        case failed
        case finished
        case cancelled
    }

    @ObservedObject private var host: Host
    private let entryId: String
    @State private var status = Status.loading
    @State private var progress: ZWaveJSRebuildRoutesProgress?

    init(host: Host, entryId: String) {
        self.host = host
        self.entryId = entryId
    }

    var body: some View {
        IntegrationPageScroll {
            switch status {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 120)
            case .ready:
                Text(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesIntroduction)
                Text(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesTrafficWarning)
                    .italic()
            case .started:
                Text(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesInProgress)
                    .bold()
                Text(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesRunInBackground)
                HAProgressBar(
                    value: progress?.fraction,
                    label: FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesInProgress
                )
            case .failed:
                HAAlertView(
                    FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesFailed,
                    alertType: .error
                )
            case .finished:
                HAAlertView(
                    FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesComplete,
                    alertType: .success
                )
            case .cancelled:
                HAAlertView(
                    FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesCancelled,
                    alertType: .warning
                )
            }
            if let progress, status != .ready, status != .loading {
                HAGroupedList {
                    HAListItemValue(
                        label: FrontendStrings.format(
                            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesProgressInProgress,
                            ["count": progress.count(.pending)]
                        ),
                        value: String(progress.count(.pending))
                    )
                    HAListItemValue(
                        label: FrontendStrings.format(
                            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesProgressCompleted,
                            ["count": progress.count(.done)]
                        ),
                        value: String(progress.count(.done))
                    )
                    if progress.count(.failed) > 0 {
                        HAListItemValue(
                            label: FrontendStrings.format(
                                FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesProgressFailed,
                                ["count": progress.count(.failed)]
                            ),
                            value: String(progress.count(.failed))
                        )
                    }
                    if progress.count(.skipped) > 0 {
                        HAListItemValue(
                            label: FrontendStrings.format(
                                FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesProgressSkipped,
                                ["count": progress.count(.skipped)]
                            ),
                            value: String(progress.count(.skipped))
                        )
                    }
                }
            }
        }
        .dashboardBottomButtons {
            if status == .ready || status == .started {
                Button {
                    Task {
                        status == .ready ? await start() : await stop()
                    }
                } label: {
                    Text(
                        status == .ready
                            ? FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesStartRebuildingRoutes
                            : FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesStopRebuildingRoutes
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task {
            if case let .success(value) = await host.integrations(.zwaveJS(.networkStatus(entryId: entryId))),
               ZWaveJSNetwork(value: value).controller.isRebuildingRoutes {
                status = .started
            } else {
                status = .ready
            }
        }
        .task(id: status == .started) {
            guard status == .started else {
                return
            }
            for await message in host.integrationsEvents(.zwaveJS(.rebuildRoutesProgress(entryId: entryId))) {
                let event = message["event"]?.stringValue
                if event == "rebuild routes progress", let read = ZWaveJSRebuildRoutesProgress(message: message) {
                    progress = read
                }
                if event == "rebuild routes done" {
                    status = .finished
                    break
                }
            }
        }
    }

    private func start() async {
        switch await host.integrations(.zwaveJS(.beginRebuildingRoutes(entryId: entryId))) {
        case .success: status = .started
        case .failure: status = .failed
        }
    }

    private func stop() async {
        _ = await host.integrations(.zwaveJS(.stopRebuildingRoutes(entryId: entryId)))
        status = .cancelled
    }
}

#Preview {
    NavigationStack {
        ZWaveJSRebuildNetworkRoutesSheet(
            host: DashboardIntegrationsPreviewFixtures.host(),
            entryId: DashboardZWaveJSPreviewFixtures.entryId
        )
    }
}
