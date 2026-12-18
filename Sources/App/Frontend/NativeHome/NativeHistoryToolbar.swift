import HADashboardUI
import Shared
import SwiftUI

/// The bar under the title of the history and activity pages: the chip that opens their sources,
/// and the stretch of time with its arrows. The frontend's 56-point `.toolbar` row, over a rule.
struct NativeHistoryToolbar: View {
    let sourcesLabel: String
    let hasSources: Bool
    @Binding var interval: DateInterval
    let presenter: DashboardEntityPresenter
    let isLoading: Bool
    let onSources: () -> Void
    let onPickRange: () -> Void

    var body: some View {
        VStack(spacing: .zero) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DesignSystem.Spaces.two) {
                    HAFilterPaneChip(sourcesLabel, isActive: hasSources, action: onSources)
                    HADateRangeNav(
                        label: presenter.dateRangeText(interval),
                        isDisabled: isLoading,
                        onPrevious: { interval = HistoryRange.shift(interval, by: -1, calendar: calendar) },
                        onNext: { interval = HistoryRange.shift(interval, by: 1, calendar: calendar) },
                        onPick: onPickRange
                    )
                }
                .padding(.horizontal, DesignSystem.Spaces.two)
                .frame(height: 56)
            }
            Rectangle()
                .fill(Color.haDivider)
                .frame(height: DesignSystem.Border.Width.default)
        }
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        return calendar
    }
}

#Preview {
    NativeHistoryToolbar(
        sourcesLabel: "Sources: 3",
        hasSources: true,
        interval: .constant(DateInterval(start: Date(), duration: 3 * 3600)),
        presenter: NativeHomeViewModel(server: ServerFixture.standard).context.presenter,
        isLoading: false,
        onSources: {},
        onPickRange: {}
    )
}
