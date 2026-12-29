import HADashboardPanelsKit
import Shared
import SwiftUI

/// The Matter panel's first page (`matter-config-dashboard`), under the system's bar: whether the
/// integration is loaded and how many devices it has (with those the network's topology says do
/// not answer), "My network" with its devices and entities and the way to its map, the options,
/// and the Thread panel where Thread is loaded. The bar's button adds a device.
struct MatterDashboardPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    @State private var entry: DashboardSystemLoadState<ConfigEntry?> = .loading
    @State private var registryDevices: [ConfigDevice] = []
    @State private var offline: Int?
    @State private var isAdding = false

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        Group {
            switch entry {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(entry):
                if let entry {
                    content(entry)
                } else {
                    HAEmptyStateView(
                        icon: .alertCircleOutlineIcon,
                        description: L10n.NativeHome.Integrations.Common.failedToLoad
                    ) {}
                }
            }
        }
        .navigationTitle("Matter")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isAdding = true
                } label: {
                    Label(FrontendStrings.uiPanelConfigMatterPanelAddDevice, systemSymbol: .plus)
                }
            }
        }
        .sheet(isPresented: $isAdding, onDismiss: { Task { await load() } }) {
            NavigationStack {
                MatterAddDeviceSheet(host: host)
            }
            .modifier(host.surroundings())
        }
        .task {
            await load()
        }
    }

    private func content(_ entry: ConfigEntry) -> some View {
        let deviceIds = Set(registryDevices.filter { $0.configEntries.contains(entry.entryId) }.map(\.id))
        let entityCount = host.context.hass.entities.values.filter { $0.deviceId.map(deviceIds.contains) ?? false }
            .count
        let isOnline = entry.state == .loaded
        return IntegrationPageScroll {
            HAGroupedList {
                MatterNetworkStatusRow(
                    isOnline: isOnline,
                    status: isOnline ? FrontendStrings.uiPanelConfigMatterPanelStatusOnline : FrontendStrings
                        .uiPanelConfigMatterPanelStatusOffline,
                    detail: [
                        FrontendStrings.format(
                            FrontendStrings.uiPanelConfigMatterPanelDevices,
                            ["count": deviceIds.count]
                        ),
                        offline
                            .flatMap {
                                $0 > 0 ?
                                    "(\(FrontendStrings.format(FrontendStrings.uiPanelConfigMatterPanelDevicesOffline, ["count": $0])))" :
                                    nil
                            },
                    ].compactMap { $0 }.joined(separator: " ")
                )
            }
            HAGroupedList(header: FrontendStrings.uiPanelConfigMatterPanelMyNetworkTitle) {
                link(
                    "/config/devices/dashboard?historyBack=1&config_entry=\(entry.entryId)&status=disabled",
                    FrontendStrings.format(
                        FrontendStrings.uiPanelConfigMatterPanelDeviceCount,
                        ["count": deviceIds.count]
                    ),
                    icon: .devicesIcon
                )
                link(
                    "/config/entities?historyBack=1&config_entry=\(entry.entryId)",
                    FrontendStrings.format(FrontendStrings.uiPanelConfigMatterPanelEntityCount, ["count": entityCount]),
                    icon: .shapeIcon
                )
                link(
                    MatterRoute.visualization.address,
                    FrontendStrings.uiPanelConfigMatterPanelShowMap,
                    icon: .vectorPolylineIcon
                )
            }
            HAGroupedList {
                link(
                    MatterRoute.options.address,
                    FrontendStrings.uiPanelConfigMatterPanelOptionsTitle,
                    FrontendStrings.uiPanelConfigMatterPanelOptionsDescription,
                    icon: .tuneIcon
                )
                if host.context.hass.components.contains("thread") {
                    link(
                        "/config/thread",
                        FrontendStrings.uiPanelConfigMatterPanelThreadPanel,
                        FrontendStrings.uiPanelConfigMatterPanelThreadPanelDescription,
                        icon: .accessPointNetworkIcon
                    )
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func link(
        _ path: String,
        _ headline: String,
        _ supportingText: String? = nil,
        icon: MaterialDesignIcons
    ) -> some View {
        IntegrationLinkRow(path: path, headline: headline, supportingText: supportingText, icon: icon) {
            host.presentUnavailable(headline)
        }
    }

    private func load() async {
        switch await host.integrations(.common(.configEntries(domain: "matter"))) {
        case let .success(value):
            entry = .loaded(ConfigEntry.list(from: value).first { !$0.isDisabled && !$0.isIgnored })
        case let .failure(failure):
            if entry.value == nil {
                entry = .failed(failure.message)
            }
            return
        }
        guard let found = entry.value ?? nil else {
            return
        }
        if case let .success(value) = await host.config(.devices) {
            registryDevices = ConfigDevice.list(from: value)
        }
        let deviceIds = Set(registryDevices.filter { $0.configEntries.contains(found.entryId) }.map(\.id))
        // The topology is optional: a server that cannot give it counts nothing as offline.
        if case let .success(value) = await host.integrations(.matter(.networkTopology(refresh: false))) {
            offline = MatterNetworkTopology(value: value).nodes
                .filter { $0.deviceId.map(deviceIds.contains) == true && $0.isAvailable == false }.count
        } else {
            offline = 0
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        MatterDashboardPage(host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
