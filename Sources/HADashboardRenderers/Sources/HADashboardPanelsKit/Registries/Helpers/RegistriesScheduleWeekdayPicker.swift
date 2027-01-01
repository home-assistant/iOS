import HADashboardUIKit
import SwiftUI

/// Chips for the days of the week, any number of them chosen, in the user's week order: the
/// frontend's `ha-schedule-weekday-picker`.
struct RegistriesScheduleWeekdayPicker: View {
    @Environment(\.locale) private var locale
    let label: String
    @Binding var selection: [RegistriesScheduleWeekday]
    /// A day that is shown but cannot be chosen.
    var excluded: RegistriesScheduleWeekday?

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Text(label)
                .haFont(.system(size: 14))
                .haTextStyle(.primary)
            FlowLayout(spacing: DesignSystem.Spaces.one) {
                ForEach(RegistriesScheduleWords.weekdays(locale)) { day in
                    HAFilterChip(
                        RegistriesScheduleWords.name(of: day, locale: locale, isShort: true),
                        isSelected: selection.contains(day),
                        showsLeadingCheck: false
                    ) {
                        if selection.contains(day) {
                            selection.removeAll { $0 == day }
                        } else {
                            selection.append(day)
                        }
                    }
                    .disabled(day == excluded)
                    .opacity(day == excluded ? 0.5 : 1)
                    .accessibilityLabel(RegistriesScheduleWords.name(of: day, locale: locale))
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }
}

#Preview {
    RegistriesScheduleWeekdayPicker(label: "Days", selection: .constant([.monday, .friday]), excluded: .sunday)
        .padding()
}
