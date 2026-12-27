import HADashboardPanelsKit
import SwiftUI

/// The Zigbee panel's first page (`zha-config-dashboard`), under the system's bar: whether the
/// network is online and how many devices it has, "My network" with its devices, entities and
/// groups and the way to its map, the options, network information and network health (with how
/// many devices need attention), the configuration's other sections, and the backup: download one,
/// or migrate to another adapter through the integration's options flow. The bar's button adds
/// devices.
struct ZHADashboardPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var entry: DashboardSystemLoadState<ConfigEntry?> = .loading
    @State private var configuration: ZHAConfiguration?
    @State private var devices: [ZHADevice]?
    @State private var groupCount: Int?
    @State private var registryDevices: [ConfigDevice] = []
    @State private var registryEntities: [ConfigEntity]?
    @State private var loadError: String?
    @State private var backupState = HAProgressButtonState.idle
    @State private var share: DashboardShareItem?
    @State private var notice: ZHANotice?
    @State private var error: String?
    @State private var pushed: String?
    @State private var migration: DataEntryFlowStart?

    init(host: Host) {
        self.host = host
    }

    private var strings: DashboardZHAStrings {
        integrationsStrings.zha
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
                    HAEmptyStateView(icon: .zigbeeIcon, description: strings.devicePageNotFound) {}
                }
            }
        }
        .navigationTitle(strings.networkCaption)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    pushed = ZHARoute.add(viaIEEE: nil).address
                } label: {
                    Label(strings.addDevice, systemSymbol: .plus)
                }
            }
        }
        .integrationPush($pushed) { _ in host.presentUnavailable(strings.addDevice) }
        .integrationError($error)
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
        .dashboardDataEntryFlow(host: host, start: $migration)
        .task {
            await load()
        }
    }

    private func content(_ entry: ConfigEntry) -> some View {
        let deviceCount = registryDevices.filter { $0.configEntries.contains(entry.entryId) }.count
        let entityCount = host.context.hass.entities.values.filter { $0.platform == "zha" }.count
        let offline = devices?.filter { !$0.isAvailable }.count ?? 0
        let isOnline = entry.state == .loaded && (offline < deviceCount || deviceCount == 0)
        return IntegrationPageScroll {
            if entry.state != .loaded {
                HAAlertView(
                    [strings.entryState(entry.state), entry.reason].compactMap { $0 }.joined(separator: ": "),
                    alertType: .error
                )
            } else if let loadError {
                HAAlertView(loadError, alertType: .error)
            }
            HAGroupedList {
                ZHANetworkStatusRow(
                    isOnline: isOnline,
                    status: isOnline ? strings.configurationPageStatusOnline : strings.configurationPageStatusOffline,
                    detail: [
                        strings.configurationPageDevices(deviceCount),
                        devices != nil && offline > 0 ? "(\(strings.configurationPageDevicesOffline(offline)))" : nil,
                    ].compactMap { $0 }.joined(separator: " ")
                )
            }
            HAGroupedList(header: strings.configurationPageMyNetworkTitle) {
                link(
                    "/config/devices/dashboard?historyBack=1&config_entry=\(entry.entryId)&status=disabled",
                    strings.configurationPageDeviceCount(deviceCount),
                    icon: .devicesIcon
                )
                link(
                    "/config/entities?historyBack=1&config_entry=\(entry.entryId)",
                    strings.configurationPageEntityCount(entityCount),
                    icon: .shapeIcon
                )
                link(
                    ZHARoute.groups.address,
                    groupCount.map { strings.configurationPageGroupCount($0) } ?? strings.groupsCaption,
                    icon: .folderMultipleOutlineIcon
                )
                link(
                    ZHARoute.visualization(deviceId: nil).address,
                    strings.configurationPageShowMap,
                    icon: .vectorPolylineIcon
                )
            }
            HAGroupedList {
                link(
                    ZHARoute.options.address,
                    strings.configurationPageOptionsTitle,
                    strings.configurationPageOptionsDescription,
                    icon: .tuneIcon
                )
                link(
                    ZHARoute.networkInfo.address,
                    strings.configurationPageNetworkInfoTitle,
                    strings.configurationPageNetworkInfoDescription,
                    icon: .informationOutlineIcon
                )
                link(
                    ZHARoute.networkHealth.address,
                    strings.configurationPageNetworkHealthTitle,
                    attention > 0
                        ? strings.configurationPageNetworkHealthAttention(attention)
                        : strings.configurationPageNetworkHealthDescription,
                    icon: .heartPulseIcon
                )
                ForEach(configuration?.otherSections ?? [], id: \.self) { section in
                    link(ZHARoute.section(id: section).address, sectionTitle(section), icon: .tuneIcon)
                }
            }
            HAGroupedList {
                ZHAActionRow(
                    headline: strings.configurationPageDownloadBackup,
                    supportingText: strings.configurationPageDownloadBackupDescription
                ) {
                    IntegrationProgressButton(
                        strings.configurationPageDownloadBackupAction,
                        icon: .downloadIcon,
                        state: backupState,
                        isPlain: true
                    ) {
                        Task {
                            await downloadBackup()
                        }
                    }
                    .disabled(entry.state != .loaded)
                }
                ZHAActionRow(
                    headline: strings.configurationPageMigrateRadio,
                    supportingText: strings.configurationPageMigrateRadioDescription
                ) {
                    Button(strings.configurationPageMigrateRadioAction) {
                        migration = .options(entryId: entry.entryId, domain: entry.domain)
                    }
                    .buttonStyle(.haCompact(appearance: .plain))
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

    /// `component.zha.config_panel.<section>.title`, or the section's own name.
    private func sectionTitle(_ section: String) -> String {
        host.context.presenter.wording.translations["component.zha.config_panel.\(section).title"] ?? section
    }

    /// How many devices need attention on the network health page: battery readings are not
    /// needed for those findings.
    private var attention: Int {
        guard let devices, let registryEntities else {
            return 0
        }
        let withEntities = Set(registryEntities.compactMap(\.deviceId))
        let disabled = Set(registryDevices.filter { $0.disabledBy != nil }.map(\.id))
        return ZHANetworkHealth.attentionCount(ZHANetworkHealth(devices: devices).findings(
            batteryLevel: { _ in nil },
            isDisabled: { $0.deviceRegistryId.map(disabled.contains) ?? false },
            hasRegisteredEntities: { $0.deviceRegistryId.map(withEntities.contains) ?? false }
        ))
    }

    private func load() async {
        switch await host.integrations(.common(.configEntries(domain: "zha"))) {
        case let .success(value):
            let found = ConfigEntry.list(from: value).first { !$0.isDisabled && !$0.isIgnored }
            entry = .loaded(found)
            // The server only has the Zigbee commands once the entry is loaded.
            guard found?.state == .loaded else {
                return
            }
        case let .failure(failure):
            if entry.value == nil {
                entry = .failed(failure.message)
            }
            return
        }
        if case let .success(value) = await host.integrations(.zha(.configuration)) {
            configuration = ZHAConfiguration(value: value)
        }
        switch await host.integrations(.zha(.devices)) {
        case let .success(value):
            devices = ZHADevice.list(from: value)
            loadError = nil
        case let .failure(failure):
            loadError = failure.message ?? integrationsStrings.failedToLoad
        }
        if case let .success(value) = await host.integrations(.zha(.groups)) {
            groupCount = value.arrayValue?.count
        }
        if case let .success(value) = await host.config(.devices) {
            registryDevices = ConfigDevice.list(from: value)
        }
        if case let .success(value) = await host.config(.entities) {
            registryEntities = ConfigEntity.list(from: value)
        }
    }

    /// Reads a backup from the coordinator, which can take half a minute, and hands its file to
    /// the system's share sheet, as the frontend downloads it.
    private func downloadBackup() async {
        backupState = .inProgress
        switch await host.integrations(.zha(.createNetworkBackup)) {
        case let .failure(failure):
            backupState = .failure
            notice = ZHANotice(title: strings.configurationPageBackupFailed, text: failure.message ?? "")
        case let .success(value):
            let backup = ZHANetworkBackupResult(value: value)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(backup.fileBaseName).json")
            guard let text = backup.fileText,
                  (try? text.write(to: url, atomically: true, encoding: .utf8)) != nil else {
                backupState = .failure
                return
            }
            backupState = .success
            share = DashboardShareItem(items: [url])
            if !backup.isComplete {
                notice = ZHANotice(
                    title: strings.configurationPageBackupIncompleteTitle,
                    text: strings.configurationPageBackupIncompleteText
                )
            }
        }
        try? await Task.sleep(for: .seconds(2))
        backupState = .idle
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZHADashboardPage(host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
