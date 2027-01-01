import HADashboardUIKit
import SwiftUI

/// The week of a schedule helper (`ha-schedule-form`'s editor): under "Schedule", each day in the
/// user's week order with its time blocks, a block opening the block editor, a day's menu copying
/// it to other days or clearing it, and "New time block" under the week.
///
/// The frontend draws the week as a timeline, a row a day with the blocks as bars that are drawn,
/// dragged and resized on it. Here a day lists its blocks by their times, and a block is made and
/// changed in the block editor alone.
struct RegistriesScheduleEditor: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.locale) private var locale
    @EnvironmentObject private var context: DashboardContext
    @Binding var week: RegistriesScheduleWeek
    @State private var editing: RegistriesScheduleBlockTarget?
    @State private var copying: RegistriesScheduleWeekday?

    var body: some View {
        let words = strings.helpers
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            Text(words.schedule)
                .haFont(.system(size: 16, weight: .medium))
                .haTextStyle(.primary)
                .accessibilityAddTraits(.isHeader)
            ForEach(RegistriesScheduleWords.weekdays(locale)) { day in
                dayView(day)
            }
            Button {
                editing = RegistriesScheduleBlockTarget(source: nil)
            } label: {
                HStack(spacing: DesignSystem.Spaces.half) {
                    MaterialDesignIconsImage(icon: .plusIcon, size: 18)
                    Text(words.scheduleNewBlock)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryQuietButton)
        }
        .sheet(item: $editing) { target in
            NavigationStack {
                RegistriesScheduleBlockPage(week: week, source: target.source) { week = $0 }
            }
            .haSoftTopEdge()
        }
        .sheet(item: $copying) { day in
            NavigationStack {
                RegistriesScheduleCopyPage(day: day) { targets in
                    week = week.copying(day, to: targets)
                }
            }
            .haSoftTopEdge()
        }
    }

    private func dayView(_ day: RegistriesScheduleWeekday) -> some View {
        let words = strings.helpers
        let name = RegistriesScheduleWords.name(of: day, locale: locale)
        let blocks = week[day]
        return VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HStack(spacing: DesignSystem.Spaces.one) {
                Text(name)
                    .haFont(.system(size: 14, weight: .medium))
                    .haTextStyle(.secondary)
                Spacer(minLength: .zero)
                Menu {
                    Button(words.scheduleCopyDay) {
                        copying = day
                    }
                    Button(words.scheduleClearDay, role: .destructive) {
                        week = week.clearing(day)
                    }
                    .disabled(blocks.isEmpty)
                } label: {
                    MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                        .haTextStyle(.secondary)
                        .frame(width: DesignSystem.Spaces.four, height: DesignSystem.Spaces.four)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(words.scheduleDayOptions(name))
            }
            ForEach(Array(blocks.enumerated()), id: \.offset) { index, block in
                blockRow(block, day: name) {
                    editing = RegistriesScheduleBlockTarget(source: RegistriesScheduleBlockRef(day: day, index: index))
                }
            }
        }
    }

    private func blockRow(_ block: RegistriesScheduleBlock, day: String, action: @escaping () -> Void) -> some View {
        let words = strings.helpers
        let from = RegistriesScheduleWords.time(block.from, presenter: context.presenter)
        let to = RegistriesScheduleWords.time(block.to, presenter: context.presenter)
        let hasData = !(block.data ?? [:]).isEmpty
        return Button(action: action) {
            RegistriesHelperOutlinedRow {
                Text("\(from) – \(to)")
                    .haTextStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if hasData {
                    MaterialDesignIconsImage(icon: .codeBracesIcon, size: 20)
                        .haTextStyle(.secondary)
                }
                MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                    .haTextStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            hasData ? words.scheduleBlockLabelWithData(day, from, to) : words.scheduleBlockLabel(day, from, to)
        )
    }
}

#Preview {
    ScrollView {
        RegistriesScheduleEditor(week: .constant(RegistriesScheduleWeek([
            "monday": [["from": "06:30:00", "to": "08:30:00"], ["from": "17:00:00", "to": "22:00:00"]],
            "saturday": [["from": "08:00:00", "to": "00:00:00", "data": ["temperature": 21]]],
        ])))
        .padding()
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
