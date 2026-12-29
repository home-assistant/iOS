import HADashboardPanelsKit
import Shared
import SwiftUI

/// A Z-Wave network's first page (`zwave_js-config-dashboard`), under the system's bar: whether
/// the network is online and how many devices it has (with those offline, not ready and not yet
/// included), "My network" with its devices, entities and provisioned devices and the way to its
/// map, the options, statistics, logs, analytics and network information, and the backup of the
/// controller's memory. The bar's buttons read everything again and add a device, the second only
/// while the controller can include one.
///
/// A backup is read over its subscription and handed to the system's share sheet. Restoring one
/// takes a file to pick, and migrating to another adapter is a reconfigure flow on this entry:
/// neither has a native version yet, and their rows say so.
struct ZWaveJSDashboardPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    private let entryId: String
    @State private var entry: DashboardSystemLoadState<ConfigEntry> = .loading
    @State private var hasSeveralNetworks = false
    @State private var network: ZWaveJSNetwork?
    @State private var provisioning: [ZWaveJSProvisioningEntry] = []
    @State private var dataCollection: Bool?
    @State private var registryDevices: [ConfigDevice] = []
    @State private var backupProgress: Int?
    @State private var backupRun = 0
    @State private var share: DashboardShareItem?
    @State private var notice: ZWaveJSNotice?
    @State private var pushed: String?
    @State private var isAddingNode = false
    @State private var isRemovingNode = false

    init(host: Host, entryId: String) {
        self.host = host
        self.entryId = entryId
    }

    var body: some View {
        Group {
            switch entry {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(entry):
                if ZWaveJSEntryError.states.contains(entry.state) {
                    HAEmptyStateView(
                        icon: .alertCircleOutlineIcon,
                        heading: entry.title,
                        description: ZWaveJSEntryError.text(of: entry)
                    ) {}
                } else if let network {
                    content(network)
                } else {
                    DashboardSystemLoadingView(failure: nil)
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsNavigationGeneral)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    Task {
                        await load()
                    }
                } label: {
                    Label(FrontendStrings.uiCommonRefresh, systemSymbol: .arrowClockwise)
                }
                Button {
                    isAddingNode = true
                } label: {
                    Label(FrontendStrings.uiPanelConfigZwaveJsCommonAddNode, systemSymbol: .plus)
                }
                .disabled(network?.allowsInclusion != true)
            }
        }
        .sheet(isPresented: $isAddingNode, onDismiss: { Task { await load() } }) {
            NavigationStack {
                ZWaveJSAddNodeSheet(
                    host: host,
                    entryId: entryId,
                    longRangeSupported: network?.controller.supportsLongRange == true
                )
            }
            .modifier(host.surroundings())
        }
        .sheet(isPresented: $isRemovingNode, onDismiss: { Task { await load() } }) {
            NavigationStack {
                ZWaveJSRemoveNodeSheet(host: host, entryId: entryId, skipsConfirmation: true)
            }
            .modifier(host.surroundings())
        }
        .integrationPush($pushed) { _ in host.presentUnavailable(FrontendStrings.uiPanelConfigZwaveJsDashboardShowMap) }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: {
            if !$0 {
                notice = nil
            }
        }), presenting: notice) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { notice in
            Text(notice.text)
        }
        .dashboardShareSheet(item: $share)
        .task(id: entryId) {
            await load()
            // An inclusion or exclusion already under way is shown, as the frontend shows it.
            if network?.isConnected == true {
                switch network?.controller.inclusionState {
                case .including: isAddingNode = true
                case .excluding: isRemovingNode = true
                default: break
                }
            }
        }
        .task(id: backupRun) {
            guard backupRun > 0 else {
                return
            }
            await followBackup()
        }
    }

    private func content(_ network: ZWaveJSNetwork) -> some View {
        let deviceIds = Set(registryDevices.filter { $0.configEntries.contains(entryId) }.map(\.id))
        let entityCount = host.context.hass.entities.values.filter { $0.deviceId.map(deviceIds.contains) ?? false }
            .count
        let waiting = ZWaveJSProvisioningEntry.waitingCount(in: provisioning)
        return IntegrationPageScroll {
            HAGroupedList {
                ZWaveJSNetworkStatusRow(
                    isOnline: network.isConnected,
                    status: status(network),
                    detail: [
                        FrontendStrings.format(
                            FrontendStrings.uiPanelConfigZwaveJsDashboardDevices,
                            ["count": network.controller.nodes.count + waiting]
                        ),
                        statusParts(network, waiting: waiting),
                    ].compactMap { $0 }.joined(separator: " ")
                )
            }
            HAGroupedList(header: FrontendStrings.uiPanelConfigZwaveJsDashboardNetworkCardTitle) {
                link(
                    "/config/devices/dashboard?historyBack=1&config_entry=\(entryId)&status=disabled",
                    FrontendStrings.format(
                        FrontendStrings.uiPanelConfigZwaveJsDashboardDeviceCount,
                        ["count": deviceIds.count]
                    ),
                    icon: .devicesIcon
                )
                link(
                    "/config/entities?historyBack=1&config_entry=\(entryId)",
                    FrontendStrings.format(
                        FrontendStrings.uiPanelConfigZwaveJsDashboardEntityCount,
                        ["count": entityCount]
                    ),
                    icon: .shapeIcon
                )
                if !provisioning.isEmpty {
                    link(
                        ZWaveJSRoute.provisioned(configEntry: entryId).address,
                        FrontendStrings.format(
                            FrontendStrings.uiPanelConfigZwaveJsDashboardProvisionedCount,
                            ["count": provisioning.count]
                        ),
                        icon: .qrcodeIcon
                    )
                }
                link(
                    ZWaveJSRoute.visualization(configEntry: entryId).address,
                    FrontendStrings.uiPanelConfigZwaveJsDashboardShowMap,
                    icon: .vectorPolylineIcon
                )
            }
            HAGroupedList {
                link(
                    ZWaveJSRoute.options(configEntry: entryId).address,
                    FrontendStrings.uiPanelConfigZwaveJsDashboardOptionsTitle,
                    FrontendStrings.uiPanelConfigZwaveJsDashboardOptionsDescription,
                    icon: .tuneIcon
                )
                link(
                    ZWaveJSRoute.statistics(configEntry: entryId).address,
                    FrontendStrings.uiPanelConfigZwaveJsNavigationStatistics,
                    FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsDescription,
                    icon: .pollIcon
                )
                link(
                    ZWaveJSRoute.logs(configEntry: entryId).address,
                    FrontendStrings.uiPanelConfigZwaveJsNavigationLogs,
                    FrontendStrings.uiPanelConfigZwaveJsDashboardLogsDescription,
                    icon: .textBoxOutlineIcon
                )
                link(
                    "/config/analytics?section=zwave",
                    FrontendStrings.uiPanelConfigZwaveJsDashboardAnalyticsTitle,
                    [
                        FrontendStrings.uiPanelConfigZwaveJsDashboardAnalyticsDescription,
                        dataCollection
                            .map {
                                $0 ? FrontendStrings.uiPanelConfigZwaveJsDashboardAnalyticsOn : FrontendStrings
                                    .uiPanelConfigZwaveJsDashboardAnalyticsOff
                            },
                    ].compactMap { $0 }.joined(separator: " · "),
                    icon: .chartBoxIcon
                )
                link(
                    ZWaveJSRoute.networkInfo(configEntry: entryId).address,
                    FrontendStrings.uiPanelConfigZwaveJsDashboardNetworkInfoTitle,
                    FrontendStrings.uiPanelConfigZwaveJsDashboardNetworkInfoDescription,
                    icon: .informationOutlineIcon
                )
            }
            backup
        }
        .refreshable {
            await load()
        }
    }

    @ViewBuilder
    private var backup: some View {
        if let backupProgress {
            HAProgressBar(
                value: Double(backupProgress) / 100,
                label: "\(FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupCreating) \(backupProgress)%"
            )
            Text("\(FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupCreating) \(backupProgress)%")
                .haFont(.system(size: 14))
        } else {
            HAGroupedList {
                ZWaveJSActionRow(
                    headline: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupDownloadBackup,
                    supportingText: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupDownloadBackupDescription,
                    action: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupDownloadAction
                ) {
                    backupProgress = 0
                    backupRun += 1
                }
                ZWaveJSActionRow(
                    headline: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupRestoreBackup,
                    supportingText: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupRestoreBackupDescription,
                    action: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupRestoreAction
                ) {
                    // A file to pick: no native version yet.
                    host.presentUnavailable(FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupRestoreBackup)
                }
                ZWaveJSActionRow(
                    headline: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupMigrate,
                    supportingText: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupMigrateDescription,
                    action: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupMigrateAction
                ) {
                    // A reconfigure flow on this entry: no native version yet.
                    host.presentUnavailable(FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupMigrate)
                }
            }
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

    private func status(_ network: ZWaveJSNetwork) -> String {
        let name = entry.value?.title ?? ""
        if hasSeveralNetworks {
            return network.isConnected ? FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsNetworkStatusOnlineNamed,
                ["name": name]
            ) : FrontendStrings.format(FrontendStrings.uiPanelConfigZwaveJsNetworkStatusOfflineNamed, ["name": name])
        }
        return network.isConnected ? FrontendStrings.uiPanelConfigZwaveJsNetworkStatusOnline : FrontendStrings
            .uiPanelConfigZwaveJsNetworkStatusOffline
    }

    /// "(1 offline and 1 not ready and 1 not included)", the parts that count nothing left out.
    private func statusParts(_ network: ZWaveJSNetwork, waiting: Int) -> String? {
        var parts: [String] = []
        if network.offlineCount > 0 {
            parts.append(FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsDashboardDevicesOffline,
                ["count": network.offlineCount]
            ))
        }
        if network.notReadyCount > 0 {
            parts.append(FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsDashboardNotReady,
                ["count": network.notReadyCount]
            ))
        }
        if waiting > 0 {
            parts.append(FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsDashboardNotIncluded,
                ["count": waiting]
            ))
        }
        return parts.isEmpty ? nil : "(\(parts.joined(separator: " \(FrontendStrings.uiCommonAnd) ")))"
    }

    private func load() async {
        switch await host.integrations(.common(.configEntries(domain: "zwave_js"))) {
        case let .success(value):
            let entries = ConfigEntry.list(from: value)
            hasSeveralNetworks = entries.filter { !$0.isDisabled && !$0.isIgnored }.count > 1
            guard let found = entries.first(where: { $0.entryId == entryId }) else {
                entry = .failed(FrontendStrings.uiPanelConfigZwaveJsPickerNoEntries)
                return
            }
            entry = .loaded(found)
            guard !ZWaveJSEntryError.states.contains(found.state) else {
                return
            }
        case let .failure(failure):
            if entry.value == nil {
                entry = .failed(failure.message)
            }
            return
        }
        switch await host.integrations(.zwaveJS(.networkStatus(entryId: entryId))) {
        case let .success(value):
            network = ZWaveJSNetwork(value: value)
        case let .failure(failure):
            if network == nil {
                entry = .failed(failure.message)
            }
            return
        }
        if case let .success(value) = await host.integrations(.zwaveJS(.provisioningEntries(entryId: entryId))) {
            provisioning = ZWaveJSProvisioningEntry.list(from: value)
        }
        // The data collection's status is optional: a server that has none says nothing.
        if case let .success(value) = await host.integrations(.zwaveJS(.dataCollectionStatus(entryId: entryId))) {
            dataCollection = ZWaveJSDataCollectionStatus(value: value).isOn
        }
        if case let .success(value) = await host.config(.devices) {
            registryDevices = ConfigDevice.list(from: value)
        }
    }

    /// Follows the backup of the controller's memory: its progress, then its bytes, which are
    /// written to a file and handed to the share sheet.
    private func followBackup() async {
        var isFinished = false
        for await message in host.integrationsEvents(.zwaveJS(.backupNVM(entryId: entryId))) {
            let event = message["event"]?.stringValue
            if event == "nvm backup progress", let read = message["bytesRead"]?.doubleValue,
               let total = message["total"]?.doubleValue, total > 0 {
                backupProgress = Int((read / total * 100).rounded())
            } else if event == "finished" {
                isFinished = true
                if let data = message["data"]?.stringValue.flatMap({ Data(base64Encoded: $0) }) {
                    let stamp = ISO8601DateFormatter().string(from: Date())
                        .replacingOccurrences(of: ":", with: "-").replacingOccurrences(of: ".", with: "-")
                    let url = FileManager.default.temporaryDirectory
                        .appendingPathComponent("zwave_js_backup_\(stamp).bin")
                    if (try? data.write(to: url)) != nil {
                        share = DashboardShareItem(items: [url])
                    }
                } else {
                    notice = ZWaveJSNotice(
                        title: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupBackupFailed,
                        text: ""
                    )
                }
                break
            }
        }
        if !isFinished, !Task.isCancelled {
            notice = ZWaveJSNotice(title: FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupBackupFailed, text: "")
        }
        backupProgress = nil
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZWaveJSDashboardPage(host: host, entryId: DashboardZWaveJSPreviewFixtures.entryId)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
