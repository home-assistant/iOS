import HADashboardUIKit
import SwiftUI

/// "New time block" and "Edit time block" (`ha-schedule-block-editor` with the buttons
/// `ha-schedule-form` puts under it): a block's start and end, the days it is on and its additional
/// data, with what keeps it out of the week said under the days. Shown in a navigation stack of
/// its own, in a sheet; the frontend's panel beside the week.
struct RegistriesScheduleBlockPage: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.locale) private var locale
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    @State private var draft: RegistriesScheduleBlockDraft
    private let week: RegistriesScheduleWeek
    private let source: RegistriesScheduleBlockRef?
    private let block: RegistriesScheduleBlock
    private let onChange: (RegistriesScheduleWeek) -> Void

    /// - Parameters:
    ///   - source: The block of the week to edit, `nil` for a new one.
    ///   - onChange: Told the week with the block applied or deleted.
    init(
        week: RegistriesScheduleWeek,
        source: RegistriesScheduleBlockRef?,
        onChange: @escaping (RegistriesScheduleWeek) -> Void
    ) {
        self.week = week
        self.source = source
        let block = source.flatMap { week[$0] } ?? RegistriesScheduleBlockDraft.newBlock
        self.block = block
        _draft = State(initialValue: RegistriesScheduleBlockDraft(block: block, source: source))
        self.onChange = onChange
    }

    var body: some View {
        let words = strings.helpers
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
                    HATimeInput(value: time(\.from), label: words.scheduleStart, format: format)
                    HATimeInput(value: time(\.to), label: words.scheduleEnd, format: format)
                }
                RegistriesScheduleWeekdayPicker(label: words.scheduleDays, selection: $draft.days)
                if let problem = draft.problem(in: week, replacing: source) {
                    HAAlertView(message(problem), alertType: problem == .noDays ? .info : .error)
                }
                HAFormExpandable(
                    title: words.scheduleData,
                    description: words.scheduleDataDescription,
                    isExpanded: block.data != nil
                ) {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                        DashboardSelectorView(
                            selector: .object(options: .object([:])),
                            value: $draft.data,
                            label: words.scheduleData
                        )
                        if !draft.isDataValid {
                            HAAlertView(words.scheduleErrorData, alertType: .error)
                        }
                    }
                }
                if let source {
                    Button(strings.delete) {
                        onChange(week.removing(source))
                        dismiss()
                    }
                    .buttonStyle(.secondaryNegativeButton)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .dashboardBottomButtons {
            Button {
                if let applied = draft.applied(to: week, replacing: source) {
                    onChange(applied)
                    dismiss()
                }
            } label: {
                Text(source == nil ? strings.add : words.apply)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton)
            .disabled(!draft.isValid(in: week, replacing: source))
        }
        .navigationTitle(source == nil ? words.scheduleNewBlock : words.scheduleEditBlock)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                DashboardDismissButton(isNew: source == nil, cancelTitle: strings.cancel)
            }
        }
        .interactiveDismissDisabled(draft.isDirty(from: block, source: source))
    }

    /// The clock the times are typed on: the user's, as the frontend's time input.
    private var format: HABaseTimeInput.Format {
        context.presenter.usesAmPm ? .twelve : .twentyFour
    }

    /// One of the draft's times as the time input's hours and minutes. A time that is changed
    /// loses the seconds the API may have given it, as in the frontend.
    private func time(_ path: WritableKeyPath<RegistriesScheduleBlockDraft, String>) -> Binding<HATimeComponents> {
        Binding(
            get: {
                let parts = draft[keyPath: path].split(separator: ":").map { Int($0) ?? 0 }
                let hours = parts.first ?? 0
                let minutes = parts.dropFirst().first ?? 0
                guard format == .twelve else {
                    return HATimeComponents(hours: hours, minutes: minutes)
                }
                return HATimeComponents(
                    hours: hours.isMultiple(of: 12) ? 12 : hours % 12,
                    minutes: minutes,
                    period: hours % 24 >= 12 ? .pm : .am
                )
            },
            set: { time in
                let hours = format == .twelve ? time.hours % 12 + (time.period == .pm ? 12 : 0) : time.hours
                draft[keyPath: path] = String(format: "%02d:%02d", hours, time.minutes)
            }
        )
    }

    private func message(_ problem: RegistriesScheduleBlockProblem) -> String {
        let words = strings.helpers
        switch problem {
        case .invalidTime: return words.scheduleErrorInvalidTime
        case .endBeforeStart: return words.scheduleErrorEndBeforeStart
        case .noDays: return words.scheduleErrorNoDays
        case let .overlap(days): return words.scheduleErrorOverlap(RegistriesScheduleWords.list(days, locale: locale))
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesScheduleBlockPage(
            week: RegistriesScheduleWeek(["monday": [["from": "08:00:00", "to": "12:00:00"]]]),
            source: RegistriesScheduleBlockRef(day: .monday, index: 0)
        ) { _ in }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
