import HADashboardUIKit
import SwiftUI

/// Picks the stretch of the energy dashboard, as the frontend's picker does on a phone: its
/// presets as chips, which apply at once, or a day, which "Select" applies whole.
struct DashboardEnergyRangeSheet: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @Binding var range: EnergyDateRange
    let presenter: DashboardEntityPresenter
    @State private var day: Date

    init(range: Binding<EnergyDateRange>, presenter: DashboardEntityPresenter) {
        self._range = range
        self.presenter = presenter
        self._day = State(initialValue: range.wrappedValue.start)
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
                            ForEach(EnergyRangePreset.allCases, id: \.self) { preset in
                                HAFilterChip(preset.title(strings), isSelected: false, showsLeadingCheck: false) {
                                    range = preset.range(now: Date(), calendar: calendar)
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
                }
                .padding(.vertical, DesignSystem.Spaces.two)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.historyRangeSelect) {
                        // A chosen stretch is whole days, as the frontend's.
                        let start = calendar.startOfDay(for: day)
                        let end = (calendar.dateInterval(of: .day, for: day)?.end ?? start).addingTimeInterval(-0.001)
                        range = EnergyDateRange(start: start, end: end)
                        dismiss()
                    }
                }
            }
        }
        .haSoftTopEdge()
    }
}

#Preview {
    DashboardEnergyRangeSheet(
        range: .constant(EnergyDateRange(start: Date(), end: Date())),
        presenter: DashboardPanelsPreviewHost().context.presenter
    )
}
