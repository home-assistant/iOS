import HADashboardUIKit
import SwiftUI

/// A backup's details (`ha-config-backup-details`), under the system's bar: its type, size and
/// date with what went wrong while it was made, what of it to restore with the button that
/// restores it, where it is kept with a download from each place, and the bar's menu to download
/// or delete it. Restoring and deleting ask first, as the frontend does.
public struct DashboardBackupDetailsPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    private let backupId: String
    /// `nil` in it for a backup the server does not know.
    @State private var state = DashboardSystemLoadState<BackupContent?>.loading
    @State private var agents: [BackupAgent] = []
    @State private var storedKey: String?
    @State private var selection = BackupRestoreSelection()
    @State private var isRestoring = false
    @State private var isAskingToDelete = false
    /// The location a download waits for its key from.
    @State private var keyRequest: DashboardBackupKeyRequest?
    /// The location an undecryptable backup would be downloaded from, encrypted.
    @State private var encryptedDownloadAgent: String?
    @State private var notice: DashboardBackupNotice?
    @State private var failure: String?
    /// Whether the server runs a Supervisor: folders, apps and app-update backups only exist with one.
    @State private var hasSupervisor = false

    public init(host: Host, backupId: String) {
        self.host = host
        self.backupId = backupId
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(.some(backup)):
                list(backup)
            case .loaded(.none):
                ScrollView {
                    HAAlertView(title: strings.notFound, alertType: .warning) {
                        Text(strings.notFoundDescription(backupId))
                    }
                    .padding(DesignSystem.Spaces.two)
                }
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message ?? strings.detailsError))
            }
        }
        .navigationTitle(state.value.flatMap { $0 }?.name ?? strings.backup)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let backup = state.value.flatMap({ $0 }) {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            Task {
                                await download(backup, from: nil)
                            }
                        } label: {
                            Label(strings.download, systemSymbol: .arrowDownToLine)
                        }
                        Button(role: .destructive) {
                            isAskingToDelete = true
                        } label: {
                            Label(strings.delete, systemSymbol: .trash)
                        }
                    } label: {
                        Label(strings.menu, systemSymbol: .ellipsisCircle)
                    }
                }
            }
        }
        // `showConfirmationDialog` of `_deleteBackup`: destructive, with the frontend's words.
        .alert(strings.deleteTitle, isPresented: $isAskingToDelete) {
            Button(strings.delete, role: .destructive) {
                Task {
                    await delete()
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: {
            Text(strings.deleteText)
        }
        .alert(
            strings.decryptionUnsupportedTitle,
            isPresented: Binding(get: { encryptedDownloadAgent != nil }, set: { isPresented in
                if !isPresented {
                    encryptedDownloadAgent = nil
                }
            }),
            presenting: encryptedDownloadAgent
        ) { agentId in
            Button(panelStrings.okLabel) {
                Task {
                    await open(agentId: agentId, password: nil)
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: { _ in
            Text(strings.decryptionUnsupported)
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { isPresented in
            if !isPresented {
                notice = nil
            }
        }), presenting: notice) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { notice in
            Text(notice.text)
        }
        .systemPagesFailureAlert($failure)
        .sheet(isPresented: $isRestoring) {
            if let backup = state.value.flatMap({ $0 }) {
                NavigationStack {
                    DashboardBackupRestoreView(host: host, backup: backup, selection: selection)
                }
                .modifier(host.surroundings())
            }
        }
        .sheet(item: $keyRequest) { request in
            NavigationStack {
                DashboardBackupDownloadKeyView(host: host, backupId: backupId, agentId: request.agentId)
            }
            .modifier(host.surroundings())
        }
        .task {
            await load()
        }
    }

    private func list(_ backup: BackupContent) -> some View {
        HAInsetList {
            Section(strings.backup) {
                if backup.hasFailures {
                    HAAlertView(title: strings.summaryError, alertType: .error) {
                        Text(failures(of: backup))
                    }
                    .listRowInsets(EdgeInsets())
                }
                LabeledContent(strings.type, value: strings.name(of: backup.type(hasSupervisor: hasSupervisor)))
                LabeledContent(strings.size, value: DashboardBackupSupport.size(backup.size, locale: locale))
                LabeledContent(
                    strings.created,
                    value: host.context.presenter.dateTimeText(backup.date)
                )
            }
            Section {
                if backup.homeAssistantIncluded {
                    Toggle(isOn: $selection.homeAssistant) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(backup.databaseIncluded ? strings.pickerSettingsAndHistory : strings.pickerSettings)
                            if let version = backup.homeAssistantVersion {
                                Text(version)
                                    .haFont(.footnote)
                                    .haTextStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                ForEach(backup.folders, id: \.self) { folder in
                    Toggle(isOn: member(folder, of: \.folders)) {
                        Text(strings.name(ofFolder: folder))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                ForEach(backup.addons) { addon in
                    Toggle(isOn: member(addon.slug, of: \.addons)) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(addon.name ?? addon.slug)
                            if let version = addon.version {
                                Text(version)
                                    .haFont(.footnote)
                                    .haTextStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                Button(strings.restore, role: .destructive) {
                    isRestoring = true
                }
                .disabled(selection.isEmpty)
            } header: {
                Text(strings.restoreTitle)
            }
            .toggleStyle(.haSwitch)
            Section(strings.locations) {
                ForEach(backup.agents) { agent in
                    location(agent, of: backup)
                }
            }
        }
    }

    private func location(_ agent: BackupContentAgent, of backup: BackupContent) -> some View {
        HStack {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(DashboardBackupSupport.name(of: agent.id, among: agents, host: host, strings: strings))
                    Text(
                        !agent.succeeded ? strings.locationFailed
                            : agent.isProtected ? strings.encrypted : strings.unencrypted
                    )
                    .haFont(.footnote)
                    .foregroundStyle(
                        !agent.succeeded ? Color.haErrorColor
                            : agent.isProtected ? Color.haSuccessColor : Color.haWarningColor
                    )
                }
            } icon: {
                MaterialDesignIconsImage(icon: DashboardBackupSupport.icon(of: agent.id), size: 24)
            }
            Spacer(minLength: 8)
            if agent.succeeded {
                Menu {
                    Button {
                        Task {
                            await download(backup, from: agent.id)
                        }
                    } label: {
                        Label(strings.downloadFromLocation, systemSymbol: .arrowDownToLine)
                    }
                } label: {
                    Label(strings.menu, systemSymbol: .ellipsis)
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 32)
                }
            }
        }
    }

    private func member(
        _ id: String,
        of keyPath: WritableKeyPath<BackupRestoreSelection, Set<String>>
    ) -> Binding<Bool> {
        Binding(get: { selection[keyPath: keyPath].contains(id) }, set: { isOn in
            if isOn {
                selection[keyPath: keyPath].insert(id)
            } else {
                selection[keyPath: keyPath].remove(id)
            }
        })
    }

    /// `ha-backup-details-summary`'s list of what is missing from the backup.
    private func failures(of backup: BackupContent) -> String {
        var lines: [String] = []
        if !backup.failedAgentIds.isEmpty {
            let names = backup.failedAgentIds.map {
                DashboardBackupSupport.name(of: $0, among: agents, host: host, strings: strings)
            }
            lines.append("\(strings.failedLocations): \(names.formatted(.list(type: .and).locale(locale)))")
        }
        if !backup.failedAddons.isEmpty {
            let names = backup.failedAddons.map { $0.name ?? $0.slug }
            lines.append("\(strings.failedApps): \(names.formatted(.list(type: .and).locale(locale)))")
        }
        if !backup.failedFolders.isEmpty {
            let names = backup.failedFolders.map(strings.name(ofFolder:))
            lines.append("\(strings.failedFolders): \(names.formatted(.list(type: .and).locale(locale)))")
        }
        return lines.joined(separator: "\n")
    }

    private func load() async {
        hasSupervisor = await SystemPagesComponents.hasSupervisor(host)
        switch await host.systemPages(.backupDetails(id: backupId)) {
        case let .success(value):
            state = .loaded(value["backup"].flatMap(BackupContent.init(value:)))
        case let .failure(error):
            state = .failed(error.message)
        }
        if case let .success(value) = await host.systemPages(.backupAgents) {
            agents = BackupAgent.list(value: value)
        }
        if case let .success(value) = await host.systemPages(.backupConfig) {
            storedKey = BackupSettings(value: value).password
        }
    }

    /// `downloadBackup` of `helper/download_backup.ts`.
    private func download(_ backup: BackupContent, from agentId: String?) async {
        guard let start = BackupDownload.start(backup, agentId: agentId, storedKey: storedKey) else {
            return
        }
        switch start.step {
        case .download:
            await open(agentId: start.agentId, password: nil)
        case .askForKey:
            keyRequest = DashboardBackupKeyRequest(agentId: start.agentId)
        case let .checkStoredKey(key):
            let check = SystemPagesServerRequest.canDecryptBackupOnDownload(
                id: backup.id,
                agentId: start.agentId,
                password: key
            )
            switch await host.systemPages(check) {
            case .success:
                await open(agentId: start.agentId, password: key)
            case let .failure(error):
                switch BackupDownload.CheckFailure(code: error.code) {
                case .passwordIncorrect:
                    keyRequest = DashboardBackupKeyRequest(agentId: start.agentId)
                case .decryptNotSupported:
                    encryptedDownloadAgent = start.agentId
                case .unknown:
                    notice = DashboardBackupNotice(
                        title: strings.checkErrorTitle,
                        text: strings.checkErrorDescription(error.message ?? "")
                    )
                }
            }
        }
    }

    /// Signs the file's path and hands its address to the system, which downloads it.
    private func open(agentId: String, password: String?) async {
        let path = BackupDownload.path(backupId: backupId, agentId: agentId, password: password)
        switch await DashboardLogsDownload.url(of: path, host: host) {
        case let .success(url):
            openURL(url)
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }

    /// `_deleteBackup`, once confirmed: deletes it everywhere and goes back to the backups.
    private func delete() async {
        switch await host.systemPages(.deleteBackup(id: backupId)) {
        case .success:
            dismiss()
        case let .failure(error):
            failure = [strings.deleteFailed, error.message].compactMap { $0 }.joined(separator: "\n")
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupDetailsPage(host: DashboardSystemPagesPreviewHost(), backupId: "a1")
    }
}
