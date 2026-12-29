import HADashboardPanelsKit
import Shared
import SwiftUI

/// The Zigbee network's map (`zha-network-visualization-page`), which the frontend draws as a
/// graph: here the same network as a list. The coordinator first, then each router with the end
/// devices that are its children (as the routers' neighbour tables say, an unavailable router's
/// table left out), and last the devices no router lists as a child. Each row says what the device
/// is, how good its link is and where it is, and leads to its page. The bar's button asks the
/// server to scan the topology again.
struct ZHAVisualizationPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    /// The device registry id of the device the page was opened on, which is marked.
    private let deviceId: String?
    @State private var state = DashboardSystemLoadState<[ZHADevice]>.loading
    @State private var isRefreshing = false
    @State private var error: String?

    init(host: Host, deviceId: String? = nil) {
        self.host = host
        self.deviceId = deviceId
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(devices):
                content(devices)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZhaVisualizationCaption)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await refreshTopology()
                    }
                } label: {
                    if isRefreshing {
                        ProgressView()
                    } else {
                        Label(
                            FrontendStrings.uiPanelConfigZhaVisualizationRefreshTopology,
                            systemSymbol: .arrowClockwise
                        )
                    }
                }
                .disabled(isRefreshing)
            }
        }
        .integrationError($error)
        .task {
            await load()
        }
    }

    private func content(_ devices: [ZHADevice]) -> some View {
        let health = ZHANetworkHealth(devices: devices)
        let routers = devices.filter { $0.deviceType == .coordinator || $0.deviceType == .router }
            .sorted {
                ($0.isActiveCoordinator ? 0 : 1, $0.displayName) < ($1.isActiveCoordinator ? 0 : 1, $1.displayName)
            }
        let children = Dictionary(
            grouping: devices
                .filter { $0.deviceType != .coordinator && $0.deviceType != .router }
        ) {
            health.parents[$0.ieee] ?? ""
        }
        return IntegrationPageScroll {
            ForEach(routers) { router in
                HAGroupedList(header: router.displayName) {
                    row(router, health: health)
                    ForEach(children[router.displayName] ?? []) { child in
                        row(child, health: health)
                    }
                }
            }
            if let orphans = children[""], !orphans.isEmpty {
                HAGroupedList(header: FrontendStrings.uiPanelConfigZhaVisualizationUnknownParent) {
                    ForEach(orphans) { device in
                        row(device, health: health)
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func row(_ device: ZHADevice, health: ZHANetworkHealth) -> some View {
        let hass = host.context.hass
        let area = device.deviceRegistryId.flatMap { hass.devices[$0] }.flatMap { hass.area(hass.areaId(of: $0)) }
        let facts = [
            ZHAWords.deviceType(device.deviceType),
            device.isAvailable ? nil : FrontendStrings.uiPanelConfigZhaVisualizationOffline,
            health.linkQuality(of: device).map { FrontendStrings.format(
                FrontendStrings.uiPanelConfigZhaNetworkHealthLqiValue,
                ["lqi": HANumberInput.text(of: $0)]
            ) },
            area?.name,
        ].compactMap { $0 }
        return IntegrationLinkRow(
            path: ZHARoute.device(ieee: device.ieee, tab: nil).address,
            headline: device.displayName,
            supportingText: facts.joined(separator: " · "),
            icon: device.deviceRegistryId != nil && device
                .deviceRegistryId == deviceId ? .crosshairsGpsIcon : icon(device),
            onUnavailable: { host.presentUnavailable(device.displayName) }
        )
    }

    private func icon(_ device: ZHADevice) -> MaterialDesignIcons {
        switch device.deviceType {
        case .coordinator: .accessPointNetworkIcon
        case .router: .routerWirelessIcon
        case .endDevice, .greenPower, .unknown: .zigbeeIcon
        }
    }

    private func load() async {
        switch await host.integrations(.zha(.devices)) {
        case let .success(value):
            state = .loaded(ZHADevice.list(from: value))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }

    private func refreshTopology() async {
        isRefreshing = true
        defer { isRefreshing = false }
        switch await host.integrations(.zha(.refreshTopology)) {
        case .success:
            await load()
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZHAVisualizationPage(host: host)
    }
    .environmentObject(host.context)
}
