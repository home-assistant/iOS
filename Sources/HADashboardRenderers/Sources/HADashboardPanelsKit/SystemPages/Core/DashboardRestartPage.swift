import HADashboardUIKit
import HAKit
import SwiftUI

/// The restart dialog (`dialog-restart`), as a sheet's page under the system's bar: the quick
/// reload, restarting Home Assistant, and under More options rebooting and shutting down the
/// system (on a server with a Supervisor that tells of its host) and restarting in safe mode.
///
/// Everything but the quick reload asks first, exactly as the frontend does
/// (`show-restart-confirmation.ts`): what will happen, which automations and scripts are running
/// and will be interrupted, and, while a backup is being made, uploaded or restored, that the
/// action waits for it; the page then waits for the backup manager to be idle before it acts.
///
/// It is shown in a navigation stack of its own, in a sheet (`dashboardRestartDialog`).
public struct DashboardRestartPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    /// Whether the Supervisor told of its host: `nil` while it is asked.
    @State private var hasHostInfo: Bool?
    @State private var showsMoreOptions = false
    /// The action being asked about, with what the backup manager was doing when it was picked.
    @State private var confirming: Confirmation?
    /// The action that waits for the backup manager, or is being sent.
    @State private var running: Confirmation?
    /// Whether the backup manager's state is being read before asking.
    @State private var isChecking = false
    @State private var isReloading = false
    @State private var failure: Failure?

    private struct Confirmation: Equatable {
        let action: RestartAction
        var backupState: RestartBackupState
    }

    private struct Failure: Equatable {
        let title: String
        let message: String?
    }

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    public var body: some View {
        Group {
            if let running {
                progress(running)
            } else if hasHostInfo == nil {
                DashboardSystemLoadingView(failure: nil)
            } else {
                list
            }
        }
        .navigationTitle(strings.restartHeading)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton {
                    dismiss()
                }
            }
        }
        .alert(
            confirming.map { strings.restartConfirmTitle($0.action) } ?? "",
            isPresented: Binding(get: { confirming != nil }, set: { isPresented in
                if !isPresented {
                    confirming = nil
                }
            }),
            presenting: confirming
        ) { confirmation in
            Button(
                strings.restartConfirmAction(confirmation.action, confirmation.backupState != .idle),
                role: .destructive
            ) {
                Task {
                    await run(confirmation)
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: { confirmation in
            Text(confirmationText(confirmation))
        }
        .alert(
            failure?.title ?? panelStrings.errorLabel,
            isPresented: Binding(get: { failure != nil }, set: { isPresented in
                if !isPresented {
                    failure = nil
                }
            }),
            presenting: failure
        ) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { failure in
            Text(failure.message ?? "")
        }
        .task {
            await loadHostInfo()
        }
    }

    // MARK: The list

    private var list: some View {
        HAInsetList {
            Section {
                row(
                    title: strings.restartReloadTitle,
                    description: strings.restartReloadDescription,
                    icon: .autoFixIcon,
                    background: "#5f8a49",
                    foreground: "#ffffff"
                ) {
                    Task {
                        await reload()
                    }
                }
                actionRow(.restart, icon: .refreshIcon, background: "#ffd500", foreground: "#665500")
            } footer: {
                if isReloading {
                    Text(strings.restartReloading)
                }
            }
            Section {
                DisclosureGroup(strings.restartMoreOptions, isExpanded: $showsMoreOptions) {
                    if hasHostInfo == true {
                        actionRow(.reboot, icon: .powerCycleIcon, background: "#ba1b1b", foreground: "#ffffff")
                        actionRow(.shutdown, icon: .powerIcon, background: "#0b1d29", foreground: "#ffffff")
                    }
                    actionRow(.restartSafeMode, icon: .lifebuoyIcon, background: "#e48629", foreground: "#ffffff")
                }
            }
        }
        .disabled(isChecking || isReloading)
    }

    private func actionRow(
        _ action: RestartAction,
        icon: MaterialDesignIcons,
        background: String,
        foreground: String
    ) -> some View {
        row(
            title: strings.restartTitle(action),
            description: strings.restartDescription(action),
            icon: icon,
            background: background,
            foreground: foreground
        ) {
            Task {
                await ask(action)
            }
        }
    }

    /// `ha-list-item-button` with its icon on a disc of the action's colour.
    private func row(
        title: String,
        description: String,
        icon: MaterialDesignIcons,
        background: String,
        foreground: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.two) {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(Color(hex: foreground))
                    .frame(width: 40, height: 40)
                    .background(Color(hex: background), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .haTextStyle(.primary)
                    Text(description)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
                Spacer(minLength: 8)
                Image(systemSymbol: .chevronRight)
                    .font(.footnote.weight(.semibold))
                    .haTextStyle(.tertiary)
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: Waiting and sending

    /// `dialog-restart-wait`, and what is said while the host goes away.
    private func progress(_ running: Confirmation) -> some View {
        VStack(spacing: DesignSystem.Spaces.four) {
            ProgressView()
            Text(progressText(running))
                .multilineTextAlignment(.center)
                .haTextStyle(.secondary)
        }
        .padding(DesignSystem.Spaces.three)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func progressText(_ running: Confirmation) -> String {
        switch running.backupState {
        case .createBackup: strings.restartWaitForBackup
        case .receiveBackup: strings.restartWaitForUpload
        case .restoreBackup: strings.restartWaitForRestore
        case .idle, .blocked, .unknown:
            running.action.isHostAction
                ? strings.restartHostActionProgress(running.action)
                : strings.restartTitle(running.action)
        }
    }

    // MARK: What is asked

    /// The confirmation's text: what will happen, that a backup is waited for when one is under
    /// way, and the automations and scripts that are running (`automation-restart-status`).
    private func confirmationText(_ confirmation: Confirmation) -> String {
        var parts = [strings.restartConfirmDescription(confirmation.action)]
        switch confirmation.backupState {
        case .createBackup: parts.append(strings.restartBackupInProgress)
        case .receiveBackup: parts.append(strings.restartUploadInProgress)
        case .restoreBackup: parts.append(strings.restartRestoreInProgress)
        case .idle, .blocked, .unknown: break
        }
        let interrupted = runningAutomations
        if interrupted.isEmpty {
            parts.append(strings.restartNoInterruptAutomations)
        } else {
            let lines = [strings.restartInterruptAutomations] + interrupted.map { "• \($0)" }
            parts.append(lines.joined(separator: "\n"))
        }
        return parts.joined(separator: "\n\n")
    }

    /// The names of the automations and scripts that are running now: those whose `current` says
    /// so.
    private var runningAutomations: [String] {
        host.context.states.all
            .filter { entity in
                let domain = entity.entityId.split(separator: ".").first.map(String.init)
                guard domain == "automation" || domain == "script" else {
                    return false
                }
                let current = entity.attributes.dictionary["current"]
                return ((current as? Int) ?? (current as? Double).map(Int.init) ?? 0) > 0
            }
            .map { host.context.presenter.name(entityId: $0.entityId, entity: $0) }
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    // MARK: What the page does

    /// Reboot and shut down are offered when the Supervisor tells of its host.
    private func loadHostInfo() async {
        var components = host.context.hass.components
        if case let .success(configuration) = await host.systemPages(.coreConfig) {
            components = CoreConfiguration(value: configuration).components
        }
        guard components.contains("hassio") else {
            hasHostInfo = false
            return
        }
        if case .success = await host.systemPages(.hostInfo) {
            hasHostInfo = true
        } else {
            hasHostInfo = false
        }
    }

    /// `homeassistant.reload_all`: the dialog closes once it is done, or says why it failed.
    private func reload() async {
        isReloading = true
        defer { isReloading = false }
        switch await host.systemPages(.reloadAll) {
        case .success:
            dismiss()
        case let .failure(error):
            failure = Failure(title: strings.restartReloadFailed, message: error.message)
        }
    }

    /// Reads what the backup manager is doing, as `getBackupState` does (its events start with
    /// where it is), then asks.
    private func ask(_ action: RestartAction) async {
        isChecking = true
        defer { isChecking = false }
        var state = RestartBackupState.idle
        for await event in host.systemPagesEvents(.backupEvents) {
            if let told = RestartBackupState(event: event) {
                state = told
                break
            }
        }
        confirming = Confirmation(action: action, backupState: state)
    }

    /// Sends the action, after the backup manager is idle when it was not.
    private func run(_ confirmation: Confirmation) async {
        running = confirmation
        if confirmation.backupState != .idle {
            for await event in host.systemPagesEvents(.backupEvents) {
                guard let told = RestartBackupState(event: event) else {
                    continue
                }
                running?.backupState = told
                if told == .idle {
                    break
                }
            }
            running?.backupState = .idle
        }
        switch await host.systemPages(confirmation.action.request) {
        case .success:
            dismiss()
        case let .failure(error):
            running = nil
            // The host goes away before it answers: a refusal without words is the connection
            // being lost, which is expected.
            if confirmation.action.isHostAction, error.message == nil {
                dismiss()
            } else {
                failure = Failure(title: strings.restartFailed(confirmation.action), message: error.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardRestartPage(host: DashboardSystemPagesPreviewHost())
    }
}
