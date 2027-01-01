#if os(tvOS)
import SwiftUI

/// The `statistics-graph` card: the recorder's long-term statistics of its entities, as lines or bars.
struct TVStatisticsGraphCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let card: HADashboardStatisticsGraphCard

    /// `DEFAULT_DAYS_TO_SHOW`.
    private static let defaultDays: Double = 30

    var body: some View {
        TVGraphCard(
            title: card.title,
            range: range,
            ranges: TVGraphRange.statistics,
            // Statistics are made every five minutes or every hour.
            refreshInterval: .seconds(period == .fiveMinutes ? 300 : 3600),
            loadingText: context.strings.statisticsLoading,
            emptyText: context.strings.statisticsEmpty,
            load: load
        )
        .id(card.entities.map(\.entity))
    }

    private var range: TVGraphRange {
        TVGraphRange(hours: (card.daysToShow.flatMap { $0 > 0 ? $0 : nil } ?? Self.defaultDays) * 24)
    }

    /// The figures read of each period: all of them unless the configuration says.
    private var types: [HADashboardStatisticType] {
        let configured = (card.statTypes ?? []).filter { $0 != .unknown }
        return configured.isEmpty ? [.change, .state, .sum, .min, .max, .mean] : configured
    }

    /// `auto` is the server's default, an hour, off the energy dashboard.
    private var period: HADashboardStatisticsGraphPeriod {
        switch card.period {
        case .fiveMinutes, .hour, .day, .week, .month: card.period ?? .hour
        case .auto, .unknown, nil: .hour
        }
    }

    private var isLine: Bool {
        card.chartType != .bar && card.chartType != .barStack
    }

    private func load(_ range: TVGraphRange) async -> TVGraph {
        let statisticIds = card.entities.map(\.entity)
        let period = range == self.range ? period : range.statisticsPeriod(isLine: isLine)
        let end = Date()
        let interval = DateInterval(start: end.addingTimeInterval(-(range.hours + 1) * 3600), end: end)
        async let metadata = context.loadStatisticsMetadata(statisticIds)
        let statistics = await context.loadStatisticsDuringPeriod(DashboardStatisticsRequest(
            statisticIds: statisticIds,
            start: interval.start,
            period: period,
            types: types
        ))
        return await TVGraph.statistics(
            statistics ?? [:],
            metadata: metadata,
            of: card,
            types: types,
            period: period,
            in: interval,
            context: context,
            theme: theme
        )
    }
}

#Preview {
    TVStatisticsGraphCardView(card: HADashboardStatisticsGraphCard(value: ["entities": ["sensor.temperature"]]))
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
