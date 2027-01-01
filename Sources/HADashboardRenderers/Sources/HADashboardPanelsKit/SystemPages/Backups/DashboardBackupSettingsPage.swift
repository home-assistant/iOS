import HADashboardUIKit
import SwiftUI

/// The automatic backups' settings (`ha-config-backup-settings`), under the system's bar: when a
/// backup is made and how many are kept, what it holds and where it is kept, with the ways to more
/// locations. A change is saved a moment after it is made, as the frontend saves it.
public struct DashboardBackupSettingsPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<BackupSettings>.loading
    @State private var draft = BackupSettings()
    @State private var agents: [BackupAgent] = []
    @State private var failure: String?
    /// Whether the server runs a Supervisor: folders, apps and app-update backups only exist with one.
    @State private var hasSupervisor = false
    /// Whether the server has the cloud integration, which the way to sign in to it needs.
    @State private var hasCloud = false
    @State private var cloudStatus: CloudStatus?
    @State private var updateSettings: SupervisorUpdateSettings?
    @StateObject private var saver = DashboardSettingsSaver<BackupSettings>()
    @StateObject private var updateSaver = DashboardSettingsSaver<SupervisorUpdateSettings>()
    /// The location whose page is pushed.
    @State private var location: String?
    /// The address of the server a button leads to.
    @State private var pushed: String?
    @State private var isChangingDefaultLocation = false

    private let moreLocationsAddress = "https://www.home-assistant.io/integrations/#backup"
    private let storageAddress = "/config/storage"

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    public var body: some View {
        Group {
            switch state {
            case .loaded:
                list
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.settingsTitle)
        .navigationBarTitleDisplayMode(.large)
        .systemPagesFailureAlert($failure)
        .navigationDestination(isPresented: Binding(get: { location != nil }, set: {
            if !$0 {
                location = nil
            }
        })) {
            if let location {
                DashboardBackupLocationPage(host: host, agentId: location)
                    .modifier(host.surroundings())
            }
        }
        .integrationPush($pushed) { address in
            host.presentUnavailable(address == storageAddress ? strings.manageStorage : strings.cloudBackup)
        }
        .sheet(isPresented: $isChangingDefaultLocation) {
            NavigationStack {
                DashboardBackupDefaultLocationView(host: host)
            }
            .modifier(host.surroundings())
        }
        .task {
            await load()
        }
        .task(id: draft) {
            // Saved once the changes pause, as the frontend's debounced save.
            guard saver.needsSaving(draft) else {
                return
            }
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else {
                return
            }
            save(draft)
        }
        .onDisappear {
            // Leaving before the pause is over keeps the change, as the frontend's debounce does.
            if saver.needsSaving(draft) {
                save(draft)
            }
        }
    }

    private var list: some View {
        HAInsetList {
            DashboardBackupCycleSection(
                draft: $draft,
                presenter: host.context.presenter,
                backsUpCore: updateSettings.map { settings in
                    Binding(get: { settings.backsUpCore }, set: { setBacksUpCore($0) })
                }
            )
            DashboardBackupDataSection(
                includeHomeAssistant: nil,
                includeDatabase: $draft.includeDatabase,
                includeFolders: $draft.includeFolders,
                includeAllAddons: $draft.includeAllAddons,
                hasSupervisor: hasSupervisor
            )
            DashboardBackupLocationsSection(
                host: host,
                draft: $draft,
                agents: agents,
                cloudStatus: cloudStatus
            ) { id in
                location = id
            }
            if hasCloud, cloudStatus?.isLoggedIn != true {
                cloud
            }
            links
        }
    }

    /// The way to a location of one's own at Home Assistant Link, for who is not signed in to it.
    private var cloud: some View {
        Section {
            Label {
                DashboardBackupLabel(strings.cloudBackup, strings.cloudBackupDescription)
            } icon: {
                DashboardBackupLocationIcon(agentId: BackupAgent.cloud)
            }
            Button(strings.cloudSignIn) {
                pushed = "/config/cloud/login"
            }
            Button(strings.cloudTry) {
                pushed = "/config/cloud/register"
            }
        }
    }

    private var links: some View {
        Section {
            Button(strings.moreLocations) {
                host.context.perform(.openURL(moreLocationsAddress))
            }
            if hasSupervisor {
                Button(strings.manageStorage) {
                    pushed = storageAddress
                }
                Button(strings.changeDefaultLocation) {
                    isChangingDefaultLocation = true
                }
            }
        }
    }

    private func load() async {
        let components = await SystemPagesComponents.load(host)
        hasSupervisor = components.contains("hassio")
        hasCloud = components.contains("cloud")
        cloudStatus = await DashboardBackupSupport.cloudStatus(host, components: components)
        if case let .success(value) = await host.systemPages(.backupAgents) {
            agents = BackupAgent.list(value: value)
        }
        if hasSupervisor {
            switch await host.systemPages(.supervisorUpdateConfig) {
            case let .success(value):
                let settings = SupervisorUpdateSettings(value: value)
                if updateSettings.map(updateSaver.needsSaving) != true {
                    updateSettings = settings
                    updateSaver.read(settings)
                }
            case let .failure(error):
                failure = strings.appUpdateLoadError(error.message ?? panelStrings.errorLabel)
            }
        }
        // Coming back from a location's page reads again; what was changed meanwhile is kept.
        guard !saver.needsSaving(draft) else {
            return
        }
        switch await host.systemPages(.backupConfig) {
        case let .success(value):
            guard !saver.needsSaving(draft) else {
                return
            }
            let settings = BackupSettings(value: value)
            draft = settings
            saver.read(settings)
            state = .loaded(settings)
        case let .failure(error):
            state = .failed(error.message)
        }
    }

    /// `_supervisorUpdateConfigChanged`: the choice shows at once and goes back when refused.
    private func setBacksUpCore(_ backsUpCore: Bool) {
        guard var changed = updateSettings else {
            return
        }
        changed.backsUpCore = backsUpCore
        updateSettings = changed
        updateSaver.save(changed) { sent in
            await host.systemPages(.setSupervisorUpdateConfig(sent))
        } onFailure: { error, sent in
            failure = strings.appUpdateSaveError(error.message ?? panelStrings.errorLabel)
            if updateSettings == sent {
                updateSettings = updateSaver.saved
            }
        }
    }

    /// `saveBackupConfig`; what the server refuses is said, and the settings go back to what it holds.
    private func save(_ settings: BackupSettings) {
        saver.save(settings) { sent in
            await host.systemPages(.updateBackupConfig(sent.update))
        } onFailure: { error, sent in
            failure = error.message ?? panelStrings.errorLabel
            // What was changed since is kept, and saved in its turn.
            if draft == sent, let saved = saver.saved {
                draft = saved
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupSettingsPage(host: DashboardSystemPagesPreviewHost())
    }
}
