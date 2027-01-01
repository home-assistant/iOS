import HADashboardUIKit
import SwiftUI

/// Picks the stretch of time of the history and activity pages, as the frontend's date range
/// picker does on a phone: its presets as chips, which apply at once, or a day and the times from
/// and to, which "Select" applies.
struct DashboardDateRangeSheet: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @Binding var interval: DateInterval
    let presenter: DashboardEntityPresenter
    @State private var day: Date
    @State private var from: HATimeComponents
    @State private var to: HATimeComponents

    init(interval: Binding<DateInterval>, presenter: DashboardEntityPresenter) {
        self._interval = interval
        self.presenter = presenter
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        let start = interval.wrappedValue.start, end = interval.wrappedValue.end
        self._day = State(initialValue: start)
        self._from = State(initialValue: Self.components(
            calendar.dateComponents([.hour, .minute], from: start),
            usesTwelveHours: presenter.usesAmPm
        ))
        self._to = State(initialValue: Self.components(
            calendar.dateComponents([.hour, .minute], from: end),
            usesTwelveHours: presenter.usesAmPm
        ))
    }

    /// Whether the user's clock has twelve hours, as the time inputs then count them.
    private var usesTwelveHours: Bool {
        presenter.usesAmPm
    }

    private var format: HABaseTimeInput.Format {
        usesTwelveHours ? .twelve : .twentyFour
    }

    private static func components(_ time: DateComponents, usesTwelveHours: Bool) -> HATimeComponents {
        let hour = time.hour ?? 0
        guard usesTwelveHours else {
            return HATimeComponents(hours: hour, minutes: time.minute ?? 0)
        }
        return HATimeComponents(
            hours: hour.isMultiple(of: 12) ? 12 : hour % 12,
            minutes: time.minute ?? 0,
            period: hour < 12 ? .am : .pm
        )
    }

    /// The hour of the day, 0 to 23, the inputs stand for.
    private func hour(of time: HATimeComponents) -> Int {
        guard usesTwelveHours else {
            return time.hours
        }
        return time.hours % 12 + (time.period == .pm ? 12 : 0)
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        return calendar
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DesignSystem.Spaces.one) {
                            ForEach(HistoryRange.allCases, id: \.self) { range in
                                HAFilterChip(range.title(strings), isSelected: false, showsLeadingCheck: false) {
                                    interval = range.interval(now: Date(), calendar: calendar)
                                    dismiss()
                                }
                            }
                        }
                        .padding(.horizontal, DesignSystem.Spaces.two)
                    }
                    Rectangle()
                        .fill(Color.haDivider)
                        .frame(height: DesignSystem.Border.Width.default)
                    DatePicker("", selection: $day, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .environment(\.timeZone, presenter.timeZone)
                        .padding(.horizontal, DesignSystem.Spaces.two)
                    VStack(spacing: DesignSystem.Spaces.one) {
                        HATimeInput(value: $from, label: strings.historyRangeTimeFrom, format: format)
                        HATimeInput(value: $to, label: strings.historyRangeTimeTo, format: format)
                    }
                    .padding(.horizontal, DesignSystem.Spaces.two)
                }
                .padding(.vertical, DesignSystem.Spaces.two)
            }
            .haFormGround()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.historyRangeSelect) {
                        select()
                        dismiss()
                    }
                }
            }
        }
        .haSoftTopEdge()
    }

    /// The day from one time to the other; an end not after the start is on the next day.
    private func select() {
        let startOfDay = calendar.startOfDay(for: day)
        let start = calendar.date(bySettingHour: hour(of: from), minute: from.minutes, second: 0, of: startOfDay)
            ?? startOfDay
        var end = calendar.date(bySettingHour: hour(of: to), minute: to.minutes, second: 0, of: startOfDay)
            ?? startOfDay
        if end <= start {
            end = calendar.date(byAdding: .day, value: 1, to: end) ?? end
        }
        interval = DateInterval(start: start, end: end)
    }
}

#Preview {
    DashboardDateRangeSheet(
        interval: .constant(DateInterval(start: Date(), duration: 3 * 3600)),
        presenter: DashboardPanelsPreviewHost().context.presenter
    )
}
