import HADashboardUIKit
import SwiftUI

/// The backups' overview (`ha-config-backup-overview`), under the system's bar: how the automatic
/// backups went and when the next one is (or the way to set them up), what the manager is doing
/// while it works, how many backups there are with the way to them, the encryption key and the
/// settings with the way to change them, and the bar's buttons to hand the server a backup file
/// and to back up now, automatically or by hand.
public struct DashboardBackupOverviewPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<BackupOverview>.loading
    @State private var settings: BackupSettings?
    @State private var agents: [BackupAgent] = []
    @State private var isAskingHowToBackUp = false
    @State private var sheet: DashboardBackupOverviewSheet?
    @State private var isCreating = false
    @State private var failure: String?
    /// Whether the server runs a Supervisor: folders, apps and app-update backups only exist with one.
    @State private var hasSupervisor = false
    @State private var cloudStatus: CloudStatus?
    @State private var updateSettings: SupervisorUpdateSettings?

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    /// `_needsOnboarding`: whether the automatic backups were never set up.
    private var needsSetup: Bool {
        settings.map { !$0.automaticBackupsConfigured } ?? false
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(overview):
                list(overview)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(strings.upload, systemSymbol: .trayAndArrowUp) {
                    sheet = .upload
                }
                .disabled(state.value == nil)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if needsSetup {
                        sheet = .setup(skipsWelcome: false)
                    } else {
                        isAskingHowToBackUp = true
                    }
                } label: {
                    if isCreating {
                        ProgressView()
                    } else {
                        Label(strings.backupNow, systemSymbol: .plus)
                    }
                }
                .disabled(isCreating || state.value.map { $0.state != .idle } ?? true)
                // `dialog-new-backup`: automatic needs the encryption key the settings hold.
                .confirmationDialog(strings.backupNow, isPresented: $isAskingHowToBackUp, titleVisibility: .visible) {
                    if settings?.password?.isEmpty == false {
                        Button(strings.newAutomatic) {
                            Task {
                                await create(.generateAutomaticBackup)
                            }
                        }
                    }
                    Button(strings.newManual) {
                        sheet = .manualBackup
                    }
                    Button(panelStrings.cancelLabel, role: .cancel) {}
                } message: {
                    Text(
                        settings?.password?.isEmpty == false
                            ? "\(strings.newAutomaticDescription)\n\(strings.newManualDescription)"
                            : strings.newManualDescription
                    )
                }
            }
        }
        .sheet(item: $sheet) { sheet in
            NavigationStack {
                content(of: sheet)
            }
            .modifier(host.surroundings())
        }
        .systemPagesFailureAlert($failure)
        .task {
            await load()
            // The manager says what it does as it does it: the page reads again when it is done.
            for await event in host.systemPagesEvents(.backupEvents) {
                await follow(event)
            }
        }
    }

    @ViewBuilder
    private func content(of sheet: DashboardBackupOverviewSheet) -> some View {
        switch sheet {
        case let .setup(skipsWelcome):
            DashboardBackupSetupView(
                host: host,
                settings: settings,
                agents: agents,
                hasSupervisor: hasSupervisor,
                cloudStatus: cloudStatus,
                skipsWelcome: skipsWelcome
            ) {
                Task {
                    await create(.generateAutomaticBackup)
                }
            }
        case .manualBackup:
            DashboardBackupGenerateView(
                host: host,
                agents: agents,
                password: settings?.password,
                hasSupervisor: hasSupervisor
            ) { parameters in
                Task {
                    await create(.generateBackup(parameters))
                }
            }
        case .upload:
            DashboardBackupUploadView(host: host, hasSupervisor: hasSupervisor) {
                Task {
                    await load()
                }
            }
        case .encryptionKey:
            DashboardBackupChangeKeyView(host: host, oldKey: settings?.password) {
                Task {
                    await load()
                }
            }
        }
    }

    private func list(_ overview: BackupOverview) -> some View {
        HAInsetList {
            ForEach(overview.agentErrors.sorted { $0.key < $1.key }, id: \.key) { agentId, message in
                HAAlertView(
                    title: strings.agentError(
                        DashboardBackupSupport.name(of: agentId, among: agents, host: host, strings: strings)
                    ),
                    alertType: .error
                ) {
                    Text(message)
                }
                .listRowInsets(EdgeInsets())
            }
            Section {
                if overview.state != .idle {
                    Label {
                        Text(progressHeading(overview.state))
                            .haFont(.headline)
                    } icon: {
                        ProgressView()
                    }
                } else if needsSetup {
                    DashboardBackupSetupCard {
                        sheet = .setup(skipsWelcome: true)
                    }
                } else {
                    DashboardBackupSummaryView(overview: overview, presenter: host.context.presenter)
                }
            }
            DashboardBackupTypesSection(host: host, overview: overview, hasSupervisor: hasSupervisor)
            if let settings, !needsSetup {
                DashboardBackupKeySection(host: host, key: settings.password) {
                    sheet = .encryptionKey
                }
                DashboardBackupSettingsSummarySection(host: host, settings: settings, agents: agents)
                if hasSupervisor {
                    DashboardBackupAppUpdateSection(host: host, settings: updateSettings)
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func progressHeading(_ state: BackupManagerState) -> String {
        switch state {
        case .restoreBackup: strings.progressRestoring
        case .receiveBackup: strings.progressReceiving
        default: strings.progressCreating
        }
    }

    /// Everything is read before the page is drawn: whether the backups are set up decides what
    /// it shows first.
    private func load() async {
        let components = await SystemPagesComponents.load(host)
        hasSupervisor = components.contains("hassio")
        cloudStatus = await DashboardBackupSupport.cloudStatus(host, components: components)
        if case let .success(value) = await host.systemPages(.backupConfig) {
            settings = BackupSettings(value: value)
        }
        if case let .success(value) = await host.systemPages(.backupAgents) {
            agents = BackupAgent.list(value: value)
        }
        if hasSupervisor, case let .success(value) = await host.systemPages(.supervisorUpdateConfig) {
            updateSettings = SupervisorUpdateSettings(value: value)
        }
        switch await host.systemPages(.backupInfo) {
        case let .success(value):
            state = .loaded(BackupOverview(value: value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// A manager event: the state it is in is shown at once, and the backups are read again when
    /// it is idle again. An agent's upload progress (it names an `agent_id`) changes nothing here.
    private func follow(_ event: HADashboardValue) async {
        guard let event = BackupManagerEvent(value: event), var overview = state.value else {
            return
        }
        if event.managerState == .idle {
            await load()
        } else if overview.state != event.managerState {
            overview.state = event.managerState
            state = .loaded(overview)
        }
    }

    /// `_newBackup`: asks for the backup, says why when the server refuses, reads the list again.
    private func create(_ request: SystemPagesServerRequest) async {
        isCreating = true
        defer { isCreating = false }
        if case let .failure(error) = await host.systemPages(request) {
            failure = [strings.createFailed, error.message].compactMap { $0 }.joined(separator: "\n")
        }
        await load()
    }
}

#Preview {
    NavigationStack {
        DashboardBackupOverviewPage(host: DashboardSystemPagesPreviewHost())
    }
    .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
}
