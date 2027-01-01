import HADashboardUIKit
import SwiftUI

/// The system's page of Home Assistant's settings (`ha-config-system-navigation`), drawn the way the
/// app's settings are: a row for each of its pages the server has, with what the frontend says
/// under each (when the last backup was made, how full the disk is, whether the server is reached
/// from outside, the board it runs on), and the bar's button to restart Home Assistant.
public struct DashboardSystemPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @Environment(\.dashboardPanelNow) private var now
    @ObservedObject private var host: Host
    @State private var summary = SystemNavigationSummary()
    @State private var components: Set<String>?
    @State private var isAskingToRestart = false
    @State private var isShowingRestartDialog = false

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        let pages = SystemSettingsPage.listed(components: components ?? host.context.hass.components)
        HAInsetList {
            Section {
                ForEach(pages, id: \.self) { page in
                    DashboardConfigNavigationRow(
                        path: page.path,
                        title: title(of: page),
                        description: description(of: page),
                        icon: page.icon,
                        onUnavailable: { host.presentUnavailable(title(of: page)) }
                    )
                }
            }
        }
        .navigationTitle(strings.systemTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // The whole restart dialog on a host that answers it, the two choices otherwise.
                    if offersDashboardRestartDialog(host) {
                        isShowingRestartDialog = true
                    } else {
                        isAskingToRestart = true
                    }
                } label: {
                    Label(strings.restartHomeAssistant, systemSymbol: .power)
                }
                .confirmationDialog(
                    strings.restartConfirmTitle,
                    isPresented: $isAskingToRestart,
                    titleVisibility: .visible
                ) {
                    Button(strings.restartQuickReload) {
                        perform("reload_all")
                    }
                    Button(strings.restartConfirmAction, role: .destructive) {
                        perform("restart")
                    }
                    Button(panelStrings.cancelLabel, role: .cancel) {}
                } message: {
                    Text(strings.restartConfirmDescription)
                }
            }
        }
        .dashboardRestartDialog(host: host, isPresented: $isShowingRestartDialog)
        .task {
            await load()
        }
    }

    private func perform(_ service: String) {
        host.context.perform(.performAction(HADashboardServiceCall(domain: "homeassistant", service: service)))
    }

    private func title(of page: SystemSettingsPage) -> String {
        switch page {
        case .general: strings.generalTitle
        case .updates: strings.updatesTitle
        case .repairs: strings.repairsTitle
        case .logs: strings.logsTitle
        case .backup: strings.backupsTitle
        case .entityIdFormat: strings.entityIdFormatTitle
        case .analytics: strings.analyticsTitle
        case .ai: strings.aiTitle
        case .labs: strings.labsTitle
        case .network: strings.networkTitle
        case .storage: strings.storageTitle
        case .hardware: strings.hardwareTitle
        }
    }

    private func description(of page: SystemSettingsPage) -> String? {
        switch page {
        case .general: return strings.generalDescription
        case .updates: return strings.updatesDescription
        case .repairs: return strings.repairsDescription
        case .logs: return strings.logsDescription
        case .backup:
            guard let latest = summary.latestBackup else {
                return strings.backupsDescriptionNoBackup
            }
            let formatter = RelativeDateTimeFormatter()
            formatter.locale = locale
            return strings.backupsDescription(formatter.localizedString(for: latest, relativeTo: now ?? Date()))
        case .entityIdFormat: return strings.entityIdFormatDescription
        case .analytics: return strings.analyticsDescription
        case .ai: return strings.aiDescription
        case .labs: return strings.labsDescription
        case .network:
            return strings.networkDescription(
                summary.hasExternalAccess ? strings.networkEnabled : strings
                    .networkDisabled
            )
        case .storage:
            guard let percent = summary.percentUsed, let free = summary.diskFree else {
                return nil
            }
            return strings.storageDescription("\(percent)%", "\(free.formatted(.number.locale(locale))) GB")
        case .hardware:
            return summary.boardName ?? strings.hardwareDescription
        }
    }

    private func load() async {
        if case let .success(value) = await host.system(.coreConfiguration) {
            let configuration = CoreConfiguration(value: value)
            components = configuration.components
            summary.hasExternalAccess = configuration.externalURL != nil
        }
        let loaded = components ?? host.context.hass.components
        if loaded.contains("backup"), case let .success(value) = await host.system(.backups) {
            summary.latestBackup = SystemNavigationSummary.latestBackup(in: value)
        }
        guard loaded.contains("hassio") else {
            return
        }
        if case let .success(value) = await host.system(.supervisor(.host)) {
            summary.diskUsed = value["disk_used"]?.doubleValue
            summary.diskFree = value["disk_free"]?.doubleValue
            summary.diskTotal = value["disk_total"]?.doubleValue
        }
        if case let .success(value) = await host.system(.supervisor(.operatingSystem)),
           let board = value["board"]?.stringValue {
            summary.boardName = HardwareBoard.name(of: board)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardSystemPage(host: DashboardPanelsPreviewHost())
    }
}
