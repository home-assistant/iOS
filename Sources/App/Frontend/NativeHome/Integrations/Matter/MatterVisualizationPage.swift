import HADashboardPanelsKit
import Shared
import SwiftUI

/// The Matter network's map (`matter-network-visualization`), which the frontend draws as a
/// graph: here the same nodes as a list, by what they are (border routers, access points, routers,
/// end devices, bridges, those that do not answer), each with its network and its node id, a
/// device of the home leading to its page. The bar's button asks the server to collect the
/// topology again.
struct MatterVisualizationPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<MatterNetworkTopology>.loading
    @State private var isRefreshing = false

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigMatterVisualizationErrorLoading,
                    ["error": message ?? ""]
                )))
            case let .loaded(topology):
                if topology.nodes.isEmpty {
                    HAEmptyStateView(
                        icon: .vectorPolylineIcon,
                        description: FrontendStrings.uiPanelConfigMatterVisualizationEmpty
                    ) {}
                } else {
                    IntegrationPageScroll {
                        ForEach(MatterTopologyNodeCategory.allCases, id: \.self) { category in
                            let nodes = topology.nodes.filter { $0.category == category }
                            if !nodes.isEmpty {
                                HAGroupedList(header: MatterWords.category(category)) {
                                    ForEach(nodes) { node in
                                        row(node)
                                    }
                                }
                            }
                        }
                    }
                    .refreshable {
                        await load(refresh: true)
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigMatterVisualizationHeader)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        isRefreshing = true
                        await load(refresh: true)
                        isRefreshing = false
                    }
                } label: {
                    if isRefreshing {
                        ProgressView()
                    } else {
                        Label(
                            FrontendStrings.uiPanelConfigMatterVisualizationRefreshTopology,
                            systemSymbol: .arrowClockwise
                        )
                    }
                }
                .disabled(isRefreshing)
            }
        }
        .task {
            await load(refresh: false)
        }
    }

    @ViewBuilder
    private func row(_ node: MatterTopologyNode) -> some View {
        let device = node.deviceId.flatMap { host.context.hass.devices[$0] }
        let name = device?.displayName ?? node.ownName ?? FrontendStrings.uiPanelConfigMatterVisualizationUnknownDevice
        let facts = [
            node.networkName.flatMap { $0.isEmpty ? nil : $0 },
            node.nodeId.map { FrontendStrings.format(
                FrontendStrings.uiPanelConfigMatterVisualizationNode,
                ["node_id": String(format: "%.0f", $0)]
            ) },
        ].compactMap { $0 }.joined(separator: " · ")
        if let deviceId = node.deviceId, device != nil {
            IntegrationLinkRow(
                path: "/config/devices/device/\(deviceId)",
                headline: name,
                supportingText: facts,
                onUnavailable: { host.presentUnavailable(name) }
            )
        } else {
            HAListItemValue(label: name, value: facts)
        }
    }

    private func load(refresh: Bool) async {
        switch await host.integrations(.matter(.networkTopology(refresh: refresh))) {
        case let .success(value):
            state = .loaded(MatterNetworkTopology(value: value))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        MatterVisualizationPage(host: host)
    }
    .environmentObject(host.context)
}
