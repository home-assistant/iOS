import HADashboardUIKit
import SwiftUI

/// "Copy Monday" (`ha-schedule-form`'s copy panel): the days a day's time blocks are copied to,
/// replacing theirs. Shown in a navigation stack of its own, in a sheet.
struct RegistriesScheduleCopyPage: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @State private var targets: [RegistriesScheduleWeekday] = []
    let day: RegistriesScheduleWeekday
    /// Told the days chosen, once "Copy" is pressed.
    let onCopy: ([RegistriesScheduleWeekday]) -> Void

    var body: some View {
        let words = strings.helpers
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                RegistriesScheduleWeekdayPicker(label: words.scheduleCopyDayTo, selection: $targets, excluded: day)
                Text(words.scheduleCopyDayReplace)
                    .haFont(.system(size: 14))
                    .haTextStyle(.secondary)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dashboardBottomButtons {
            Button {
                onCopy(targets)
                dismiss()
            } label: {
                Text(words.copy)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton)
            .disabled(targets.isEmpty)
        }
        .navigationTitle(words.scheduleCopyDayTitle(RegistriesScheduleWords.name(of: day, locale: locale)))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(strings.cancel) {
                    dismiss()
                }
            }
        }
        .interactiveDismissDisabled(!targets.isEmpty)
    }
}

#Preview {
    NavigationStack {
        RegistriesScheduleCopyPage(day: .monday) { _ in }
    }
}
