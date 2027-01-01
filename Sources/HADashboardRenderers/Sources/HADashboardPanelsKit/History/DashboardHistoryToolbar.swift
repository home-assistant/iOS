import HADashboardUIKit
import SwiftUI

/// The bar under the title of the history and activity pages: the chip that opens their sources,
/// and the stretch of time with its arrows. The frontend's 56-point `.toolbar` row, over a rule.
struct DashboardHistoryToolbar: View {
    let sourcesLabel: String
    let hasSources: Bool
    @Binding var interval: DateInterval
    let presenter: DashboardEntityPresenter
    let isLoading: Bool
    let onSources: () -> Void
    let onPickRange: () -> Void

    var body: some View {
        // On one row when both fit; the date under the chip on a narrow screen, as the frontend's
        // toolbar wraps, rather than cut off at the edge. No line under it: the content scrolls
        // under it, into the bar's soft edge.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: DesignSystem.Spaces.two) {
                sourcesChip
                dateRange
            }
            .frame(height: 56)
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                sourcesChip
                dateRange
            }
            .padding(.vertical, DesignSystem.Spaces.one)
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sourcesChip: some View {
        HAFilterPaneChip(sourcesLabel, isActive: hasSources, action: onSources)
    }

    private var dateRange: some View {
        HADateRangeNav(
            label: presenter.dateRangeText(interval),
            isDisabled: isLoading,
            onPrevious: { interval = HistoryRange.shift(interval, by: -1, calendar: calendar) },
            onNext: { interval = HistoryRange.shift(interval, by: 1, calendar: calendar) },
            onPick: onPickRange
        )
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        return calendar
    }
}

#Preview {
    DashboardHistoryToolbar(
        sourcesLabel: "Sources: 3",
        hasSources: true,
        interval: .constant(DateInterval(start: Date(), duration: 3 * 3600)),
        presenter: DashboardPanelsPreviewHost().context.presenter,
        isLoading: false,
        onSources: {},
        onPickRange: {}
    )
}
