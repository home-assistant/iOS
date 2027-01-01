import HADashboardUIKit
import SwiftUI

/// The first setup of the automatic backups (`dialog-backup-onboarding`), in a sheet's stack: the
/// key the backups are encrypted with, then the recommended settings or one's own, step by step.
/// Each step saves what was chosen, so a setup that is left is picked up again where the choice is.
struct DashboardBackupSetupView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let agents: [BackupAgent]
    private let hasSupervisor: Bool
    private let cloudStatus: CloudStatus?
    private let steps: [BackupSetupStep]
    private let onFinish: () -> Void
    @State private var step: BackupSetupStep
    @State private var draft: BackupSettings
    @StateObject private var saves = DashboardSaveQueue()
    @State private var isSaving = false
    @State private var failure: String?

    /// - Parameters:
    ///   - settings: What the server holds; a key in it is one a setup made before it was left.
    ///   - skipsWelcome: Whether the welcome was said already, by the card that opens the setup.
    ///   - step: The step to open at, for a preview; `nil` for the first one.
    ///   - onFinish: Called once everything is saved, to make the first backup.
    init(
        host: Host,
        settings: BackupSettings?,
        agents: [BackupAgent],
        hasSupervisor: Bool,
        cloudStatus: CloudStatus?,
        skipsWelcome: Bool,
        step: BackupSetupStep? = nil,
        onFinish: @escaping () -> Void
    ) {
        let started = settings.flatMap { $0.password?.isEmpty == false ? $0 : nil }
        let steps = BackupSetupStep.steps(skipsWelcome: skipsWelcome, hasKey: started != nil && step != .key)
        self.host = host
        self.agents = agents
        self.hasSupervisor = hasSupervisor
        self.cloudStatus = cloudStatus
        self.steps = steps
        self.onFinish = onFinish
        _step = State(initialValue: step ?? steps[0])
        _draft = State(initialValue: started ?? Self.recommended(
            password: BackupEncryptionKey.generate(),
            hasSupervisor: hasSupervisor,
            cloudStatus: cloudStatus
        ))
    }

    private static func recommended(
        password: String?,
        hasSupervisor: Bool,
        cloudStatus: CloudStatus?
    ) -> BackupSettings {
        .recommended(
            agentIds: BackupSettings.recommendedAgentIds(
                hasSupervisor: hasSupervisor,
                isSignedInToCloud: cloudStatus?.isLoggedIn == true
            ),
            password: password
        )
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    private var title: String {
        switch step {
        case .welcome: ""
        case .key: strings.encryptionKey
        case .setup: strings.setupChoiceTitle
        case .schedule: strings.settingsTitle
        case .data: strings.backupData
        case .locations: strings.locations
        }
    }

    var body: some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if step == steps.first {
                        CloseButton()
                    } else {
                        Button(strings.back, systemImage: "chevron.backward") {
                            move(by: -1)
                        }
                    }
                }
            }
            .interactiveDismissDisabled(step != steps.first)
            .systemPagesFailureAlert($failure)
            .task(id: step) {
                // The key is saved as soon as it is shown: what is written down is what is used.
                if step == .key {
                    save(isDone: false)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .welcome:
            welcome
                .backupBottomButton(strings.next, action: goOn)
        case .key:
            HAInsetList {
                explained(strings.setupKeyDescription) {
                    DashboardBackupKeyText(key: draft.password ?? "")
                    DashboardBackupKitRow(host: host, key: draft.password ?? "")
                }
            }
            .backupBottomButton(strings.next, action: goOn)
        case .setup:
            HAInsetList {
                Section {
                    choice(strings.setupRecommended, strings.setupRecommendedDescription) {
                        draft = Self.recommended(
                            password: draft.password,
                            hasSupervisor: hasSupervisor,
                            cloudStatus: cloudStatus
                        )
                        Task {
                            await finish()
                        }
                    }
                    choice(strings.custom, strings.setupCustomDescription, action: goOn)
                }
                .disabled(isSaving)
            }
        case .schedule:
            HAInsetList {
                DashboardBackupCycleSection(draft: $draft, presenter: host.context.presenter)
            }
            .backupBottomButton(strings.next, action: goOn)
        case .data:
            HAInsetList {
                explained(strings.setupDataDescription) {}
                DashboardBackupDataSection(
                    includeHomeAssistant: nil,
                    includeDatabase: $draft.includeDatabase,
                    includeFolders: $draft.includeFolders,
                    includeAllAddons: $draft.includeAllAddons,
                    hasSupervisor: hasSupervisor
                )
            }
            .backupBottomButton(strings.next, action: goOn)
        case .locations:
            HAInsetList {
                explained(strings.setupLocationsDescription) {}
                DashboardBackupLocationsSection(host: host, draft: $draft, agents: agents, cloudStatus: cloudStatus)
            }
            .backupBottomButton(strings.setupSaveAndCreate, isDisabled: isSaving || draft.agentIds.isEmpty) {
                Task {
                    await finish()
                }
            }
        }
    }

    private var welcome: some View {
        ScrollView {
            VStack(spacing: DesignSystem.Spaces.two) {
                MaterialDesignIconsImage(icon: .backupRestoreIcon, size: 72)
                    .foregroundStyle(Color.haPrimary)
                Text(strings.setupTitle)
                    .haFont(.title2)
                Text(strings.setupDescription)
                    .haTextStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity)
        }
    }

    /// Rows under what the step is about, in a sentence.
    private func explained(_ description: String, @ViewBuilder rows: () -> some View) -> some View {
        Section {
            rows()
        } header: {
            Text(description)
                .haFont(.subheadline)
                .textCase(nil)
        }
    }

    private func choice(_ title: String, _ description: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                DashboardBackupLabel(title, description)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemSymbol: .chevronForward)
                    .haTextStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func goOn() {
        if step.savesOnNext {
            save(isDone: false)
        }
        move(by: 1)
    }

    private func move(by distance: Int) {
        guard let index = steps.firstIndex(of: step), steps.indices.contains(index + distance) else {
            return
        }
        step = steps[index + distance]
    }

    /// `_done`: the setup closes only once the server took all of it.
    private func finish() async {
        isSaving = true
        defer { isSaving = false }
        if await save(isDone: true).value {
            dismiss()
            onFinish()
        } else {
            failure = strings.setupSaveFailed
        }
    }

    /// `_save`, after the saves of the steps before it: a slow one would undo the last. A step in
    /// between that is not saved is not said, as in the frontend: the last one sends everything again.
    @discardableResult
    private func save(isDone: Bool) -> Task<Bool, Never> {
        let update = draft.setupUpdate(isDone: isDone, hasSupervisor: hasSupervisor)
        return saves.add { [host] in
            if case .success = await host.systemPages(.updateBackupConfig(update)) {
                return true
            }
            return false
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupSetupView(
            host: DashboardSystemPagesPreviewHost(),
            settings: nil,
            agents: SystemPagesBackupFixtures.agentList,
            hasSupervisor: true,
            cloudStatus: nil,
            skipsWelcome: false
        ) {}
    }
}
