import HADashboardUIKit
import SwiftUI

/// The backups page of Home Assistant's settings (`ha-config-backup-overview`), drawn the way the
/// app's settings are: how the automatic backups went and when the next one is, the bar's button
/// to back up now with the automatic backups' settings, and the backups, newest first, each
/// pushing its details.
public struct DashboardBackupsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @Environment(\.dashboardPanelNow) private var now
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<BackupsInfo>.loading
    @State private var isAskingHowToBackUp = false
    @State private var isCreating = false
    @State private var error: String?

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(info):
                list(info)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.backupsTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isAskingHowToBackUp = true
                } label: {
                    if isCreating || state.value?.isCreatingBackup == true {
                        ProgressView()
                    } else {
                        Label(strings.backupNow, systemSymbol: .plus)
                    }
                }
                .disabled(isCreating)
                .confirmationDialog(strings.backupNow, isPresented: $isAskingHowToBackUp, titleVisibility: .visible) {
                    Button(strings.backupAutomatic) {
                        Task {
                            await createBackup()
                        }
                    }
                    Button(strings.backupManual) {
                        host.presentUnavailable(strings.backupManual)
                    }
                    Button(panelStrings.cancelLabel, role: .cancel) {}
                } message: {
                    Text(strings.backupAutomaticDescription)
                }
            }
        }
        .alert(
            panelStrings.errorLabel,
            isPresented: Binding(get: { error != nil }, set: {
                if !$0 {
                    error = nil
                }
            }),
            presenting: error
        ) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .task {
            await load()
        }
    }

    private var reference: Date {
        now ?? Date()
    }

    private func relative(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: reference)
    }

    private func list(_ info: BackupsInfo) -> some View {
        HAInsetList {
            Section {
                summary(info)
            }
            Section(strings.backupMyBackups) {
                ForEach(info.backups) { backup in
                    NavigationLink {
                        DashboardBackupDetailView(backup: backup)
                            .modifier(host.surroundings())
                    } label: {
                        DashboardBackupRow(backup: backup, presenter: host.context.presenter)
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    /// `ha-backup-overview-summary`: how the automatic backups went, and when the next one is.
    private func summary(_ info: BackupsInfo) -> some View {
        let lastAutomatic = info.backups.first(where: \.isAutomatic)
        let (icon, color, heading, description): (MaterialDesignIcons, Color, String, String) =
            if info.lastAutomaticBackupFailed, let attempted = info.lastAttemptedAutomaticBackup {
                (
                    .alertIcon,
                    .haErrorColor,
                    strings.backupFailedHeading,
                    strings.backupFailedDescription(relative(attempted))
                )
            } else if let lastAutomatic {
                (
                    .checkIcon,
                    .haSuccessColor,
                    strings.backupSuccessHeading,
                    strings.backupLastSuccessful(relative(lastAutomatic.date), lastAutomatic.locations.count)
                )
            } else {
                (.alertIcon, .haWarningColor, strings.backupNoBackupHeading, strings.backupNoBackupDescription)
            }
        return VStack(alignment: .leading, spacing: 12) {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(heading)
                        .haFont(.headline)
                    Text(description)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                }
            } icon: {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(color)
            }
            Label {
                Text(nextBackup(info))
                    .haFont(.subheadline)
            } icon: {
                MaterialDesignIconsImage(icon: .calendarSyncIcon, size: 24)
                    .haTextStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func nextBackup(_ info: BackupsInfo) -> String {
        guard let next = info.nextAutomaticBackup else {
            return strings.backupNoAutomatic
        }
        let presenter = host.context.presenter
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        let day = if calendar.isDate(next, inSameDayAs: reference) {
            strings.backupToday
        } else if let tomorrow = calendar.date(byAdding: .day, value: 1, to: reference),
                  calendar.isDate(next, inSameDayAs: tomorrow) {
            strings.backupTomorrow
        } else {
            presenter.mediumDateText(next)
        }
        return strings.backupNextAutomatic(day, presenter.timeText(next))
    }

    private func load() async {
        switch await host.system(.backups) {
        case let .success(value):
            state = .loaded(BackupsInfo(value: value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// `backup/generate_with_automatic_settings`, then the list again.
    private func createBackup() async {
        isCreating = true
        defer { isCreating = false }
        if case let .failure(failure) = await host.system(.createBackup) {
            error = failure.message ?? panelStrings.errorLabel
        }
        await load()
    }
}

#Preview {
    NavigationStack {
        DashboardBackupsPage(host: DashboardPanelsPreviewHost())
    }
}
