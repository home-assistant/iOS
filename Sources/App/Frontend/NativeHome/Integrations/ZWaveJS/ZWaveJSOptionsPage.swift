import HADashboardPanelsKit
import Shared
import SwiftUI

/// The options of a Z-Wave network (`zwave_js-options-page`): rebuild the network's routes, and
/// remove a device from it, each opening its dialog as a sheet. Rebuilding waits for the client to
/// be connected; removing for the controller to be free to exclude.
struct ZWaveJSOptionsPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let entryId: String
    @State private var state = DashboardSystemLoadState<ZWaveJSNetwork>.loading
    @State private var isRebuilding = false
    @State private var isRemoving = false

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
                        ZWaveJSActionRow(
                            headline: FrontendStrings.uiPanelConfigZwaveJsCommonRebuildNetworkRoutes,
                            supportingText: FrontendStrings.uiPanelConfigZwaveJsDashboardRebuildRoutesDescription,
                            action: FrontendStrings.uiPanelConfigZwaveJsDashboardRebuildRoutesAction,
                            isDisabled: network.client.state == .disconnected
                        ) {
                            isRebuilding = true
                        }
                        ZWaveJSActionRow(
                            headline: FrontendStrings.uiPanelConfigZwaveJsCommonRemoveNode,
                            supportingText: FrontendStrings.uiPanelConfigZwaveJsDashboardRemoveNodeDescription,
                            action: FrontendStrings.uiPanelConfigZwaveJsDashboardRemoveNodeAction,
                            isDisabled: !network.allowsInclusion
                        ) {
                            isRemoving = true
                        }
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsDashboardOptionsTitle)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isRebuilding) {
            NavigationStack {
                ZWaveJSRebuildNetworkRoutesSheet(host: host, entryId: entryId)
            }
            .modifier(host.surroundings())
        }
        .sheet(isPresented: $isRemoving, onDismiss: { Task { await load() } }) {
            NavigationStack {
                ZWaveJSRemoveNodeSheet(
                    host: host,
                    entryId: entryId,
                    skipsConfirmation: state.value?.controller.inclusionState == .excluding
                )
            }
            .modifier(host.surroundings())
        }
        .task {
            await load()
        }
    }

    private func load() async {
        switch await host.integrations(.zwaveJS(.networkStatus(entryId: entryId))) {
        case let .success(value):
            state = .loaded(ZWaveJSNetwork(value: value))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ZWaveJSOptionsPage(
            host: DashboardIntegrationsPreviewFixtures.host(),
            entryId: DashboardZWaveJSPreviewFixtures.entryId
        )
    }
}
