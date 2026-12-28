import HADashboardPanelsKit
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

    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    private let entryId: String
    @State private var status = Status.loading
    @State private var progress: ZWaveJSRebuildRoutesProgress?

    init(host: Host, entryId: String) {
        self.host = host
        self.entryId = entryId
    }

    private var strings: DashboardZWaveJSStrings {
        integrationsStrings.zwaveJS
    }

    var body: some View {
        IntegrationPageScroll {
            switch status {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 120)
            case .ready:
                Text(strings.rebuildNetworkRoutesIntroduction)
                Text(strings.rebuildNetworkRoutesTrafficWarning)
                    .italic()
            case .started:
                Text(strings.rebuildNetworkRoutesInProgress)
                    .bold()
                Text(strings.rebuildNetworkRoutesRunInBackground)
                HAProgressBar(value: progress?.fraction, label: strings.rebuildNetworkRoutesInProgress)
            case .failed:
                HAAlertView(strings.rebuildNetworkRoutesRebuildingRoutesFailed, alertType: .error)
            case .finished:
                HAAlertView(strings.rebuildNetworkRoutesRebuildingRoutesComplete, alertType: .success)
            case .cancelled:
                HAAlertView(strings.rebuildNetworkRoutesRebuildingRoutesCancelled, alertType: .warning)
            }
            if let progress, status != .ready, status != .loading {
                HAGroupedList {
                    HAListItemValue(
                        label: strings.rebuildNetworkRoutesProgressInProgress(progress.count(.pending)),
                        value: String(progress.count(.pending))
                    )
                    HAListItemValue(
                        label: strings.rebuildNetworkRoutesProgressCompleted(progress.count(.done)),
                        value: String(progress.count(.done))
                    )
                    if progress.count(.failed) > 0 {
                        HAListItemValue(
                            label: strings.rebuildNetworkRoutesProgressFailed(progress.count(.failed)),
                            value: String(progress.count(.failed))
                        )
                    }
                    if progress.count(.skipped) > 0 {
                        HAListItemValue(
                            label: strings.rebuildNetworkRoutesProgressSkipped(progress.count(.skipped)),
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
                            ? strings.rebuildNetworkRoutesStartRebuildingRoutes
                            : strings.rebuildNetworkRoutesStopRebuildingRoutes
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
            }
        }
        .navigationTitle(strings.rebuildNetworkRoutesTitle)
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
