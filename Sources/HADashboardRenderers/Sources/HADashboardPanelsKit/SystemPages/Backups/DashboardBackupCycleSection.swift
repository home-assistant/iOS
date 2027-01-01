import HADashboardUIKit
import SwiftUI

/// When a backup is made and how many are kept (`ha-backup-config-schedule`,
/// `ha-backup-config-retention`), in the settings and in the first setup.
struct DashboardBackupCycleSection: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Binding var draft: BackupSettings
    let presenter: DashboardEntityPresenter
    /// Whether Home Assistant is backed up before its updates; `nil` without a Supervisor, the
    /// only one to do it.
    var backsUpCore: Binding<Bool>?
    /// Whether the custom retention is being set, which a retention of three backups alone does
    /// not say.
    @State private var isCustomRetention = false

    private static let createAction = "backup.create_automatic"
    private static let createActionDocumentation =
        "https://www.home-assistant.io/integrations/backup/#action-backupcreate_automatic"

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        Section {
            recurrence
            if hasTime {
                time
            }
            if let backsUpCore {
                Picker(selection: backsUpCore) {
                    Text(strings.updateSkip).tag(false)
                    Text(strings.updateBackUp).tag(true)
                } label: {
                    DashboardBackupLabel(strings.updatePreference, strings.updatePreferenceDescription)
                }
            }
            retention
            tip
        } header: {
            Text(strings.cycleTitle)
        } footer: {
            Text(strings.cycleDescription)
        }
    }

    /// Every day, or on the days chosen once there is one.
    private var hasTime: Bool {
        draft.recurrence == .daily || (draft.recurrence == .customDays && !draft.days.isEmpty)
    }

    @ViewBuilder
    private var recurrence: some View {
        Picker(selection: Binding(get: { draft.recurrence }, set: { draft.setRecurrence($0) })) {
            Text(strings.optionNever).tag(BackupScheduleRecurrence.never)
            Text(strings.optionDaily).tag(BackupScheduleRecurrence.daily)
            Text(strings.optionCustomDays).tag(BackupScheduleRecurrence.customDays)
        } label: {
            DashboardBackupLabel(strings.schedule, strings.scheduleDescription)
        }
        if draft.recurrence == .customDays {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                Text(strings.backupEvery)
                HStack(spacing: DesignSystem.Spaces.half) {
                    ForEach(BackupDay.allCases.filter { $0 != .unknown }, id: \.self) { day in
                        Button(strings.shortWeekdays[day.rawValue] ?? day.rawValue) {
                            draft.toggle(day)
                        }
                        .buttonStyle(.bordered)
                        .tint(draft.days.contains(day) ? Color.haPrimary : Color(uiColor: .secondaryLabel))
                        .accessibilityAddTraits(draft.days.contains(day) ? .isSelected : [])
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var time: some View {
        let range = DashboardBackupSchedule.optimalRange(presenter: presenter)
        Picker(selection: Binding(get: { draft.time != nil }, set: { isCustom in
            draft.time = isCustom ? "04:45:00" : nil
        })) {
            Text(strings.timeDefault).tag(false)
            Text(strings.custom).tag(true)
        } label: {
            DashboardBackupLabel(strings.time, strings.timeDescription(range.start, range.end))
        }
        if let time = DashboardBackupSchedule.date(draft.time) {
            DatePicker(
                selection: Binding(get: { time }, set: { draft.time = DashboardBackupSchedule.time(of: $0) }),
                displayedComponents: .hourAndMinute
            ) {
                DashboardBackupLabel(strings.customTimeLabel, strings.customTimeDescription(range.start))
            }
        }
    }

    @ViewBuilder
    private var retention: some View {
        Picker(selection: Binding(
            get: { isCustomRetention ? .custom : DashboardBackupRetentionPreset(draft.retention) },
            set: { preset in
                isCustomRetention = preset == .custom
                draft.retention = preset.retention(from: draft.retention)
            }
        )) {
            Text(strings.retentionThree).tag(DashboardBackupRetentionPreset.threeCopies)
            Text(strings.retentionForever).tag(DashboardBackupRetentionPreset.forever)
            Text(strings.custom).tag(DashboardBackupRetentionPreset.custom)
        } label: {
            DashboardBackupLabel(strings.retention, strings.retentionDescription)
        }
        if isCustomRetention || DashboardBackupRetentionPreset(draft.retention) == .custom {
            DashboardBackupCustomRetentionRow(retention: $draft.retention)
        }
    }

    /// `ha-tip`: the action an automation backs up with, leading to its documentation.
    private var tip: some View {
        var text = AttributedString(strings.scheduleTip(Self.createAction))
        if let range = text.range(of: Self.createAction) {
            text[range].link = URL(string: Self.createActionDocumentation)
        }
        return Label {
            Text(text)
                .haFont(.footnote)
                .haTextStyle(.secondary)
        } icon: {
            MaterialDesignIconsImage(icon: .lightbulbOutlineIcon, size: 24)
                .haTextStyle(.secondary)
        }
    }
}

#Preview {
    List {
        DashboardBackupCycleSection(
            draft: .constant(BackupSettings(
                retention: BackupRetention(copies: 5),
                recurrence: .customDays,
                days: [.mon]
            )),
            presenter: DashboardPreviewFixtures.context.presenter,
            backsUpCore: .constant(true)
        )
    }
}
