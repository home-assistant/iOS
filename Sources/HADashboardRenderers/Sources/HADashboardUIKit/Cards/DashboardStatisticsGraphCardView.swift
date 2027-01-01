import SwiftUI

/// The `statistics-graph` card: the recorder's long-term statistics of its entities over the last
/// days, as lines or bars, under a title that opens the history page on them. The frontend's
/// `hui-statistics-graph-card` and the `statistics-chart` it draws.
///
/// A card that follows the energy dashboard's dates (`energy_date_selection`) is drawn over its
/// own days: a dashboard has no period of its own to follow.
struct DashboardStatisticsGraphCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardNow) private var fixedNow
    @State private var statistics: [String: [DashboardStatisticsPoint]]?
    @State private var metadata: [String: DashboardStatisticMetadata] = [:]
    @State private var readAt: Date?
    /// The statistics switched off in the legend.
    @State private var hidden: Set<String> = []

    let card: HADashboardStatisticsGraphCard

    /// `DEFAULT_DAYS_TO_SHOW`.
    static let defaultDays: Double = 30

    private var statisticIds: [String] {
        card.entities.map(\.entity)
    }

    /// The figures read of each period: all of them unless the configuration says.
    private var types: [HADashboardStatisticType] {
        let configured = (card.statTypes ?? []).filter { $0 != .unknown }
        return configured.isEmpty ? [.change, .state, .sum, .min, .max, .mean] : configured
    }

    /// How long each period is. `auto` is the server's default, an hour, off the energy dashboard.
    private var period: HADashboardStatisticsGraphPeriod {
        switch card.period {
        case .fiveMinutes, .hour, .day, .week, .month: card.period ?? .hour
        case .auto, .unknown, nil: .hour
        }
    }

    private var chartType: HADashboardStatisticsChartType {
        card.chartType.flatMap { $0 == .unknown ? nil : $0 } ?? .line
    }

    private var days: Double {
        card.daysToShow.flatMap { $0 > 0 ? $0 : nil } ?? Self.defaultDays
    }

    var body: some View {
        HAStatisticsGraphCard(
            title: card.title,
            linkLabel: context.strings.history,
            onOpenLink: card.title == nil ? nil : openHistory
        ) {
            content
        }
        .task(id: "\(statisticIds)|\(types)|\(period)|\(days)|\(fixedNow?.timeIntervalSince1970 ?? 0)") {
            metadata = await context.loadStatisticsMetadata(statisticIds)
            while !Task.isCancelled {
                await load()
                // Statistics are made every five minutes or every hour.
                try? await Task.sleep(for: .seconds(period == .fiveMinutes ? 300 : 3600))
            }
        }
    }

    @ViewBuilder private var content: some View {
        if let statistics, let readAt {
            let ordered = statisticIds.compactMap { id in statistics[id].map { (statisticId: id, points: $0) } }
            if ordered.isEmpty {
                message(context.strings.statisticsEmpty)
            } else {
                chart(ordered, now: readAt)
            }
        } else {
            message(context.strings.statisticsLoading)
        }
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .haFont(.system(size: 14))
            .haTextStyle(.primary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 60)
    }

    @ViewBuilder
    private func chart(_ ordered: [(statisticId: String, points: [DashboardStatisticsPoint])], now: Date) -> some View {
        let isLine = chartType == .line || chartType == .lineStack
        let isStacked = chartType == .lineStack || chartType == .barStack
        let series = StatisticsGraphSeries.make(
            statistics: ordered,
            types: types,
            isLine: isLine,
            isStacked: isStacked,
            currentValues: currentValues,
            now: now
        ).filter { !hidden.contains($0.statisticId) }
        if isLine {
            HAHistoryChart(
                series: series.map(chartSeries),
                isStepped: false,
                height: Self.chartHeight,
                timeZone: context.presenter.timeZone,
                unit: unit,
                axisLabel: axisLabel,
                isAxisLabelEmphasized: isAxisLabelEmphasized,
                approximateTickCount: DashboardHistoryGraphCardView.tickCount,
                minimumValue: card.minYAxis,
                maximumValue: card.maxYAxis,
                fitsValues: card.fitsYData == true,
                isLogarithmic: card.usesLogarithmicScale == true,
                showsLegend: false
            )
        } else {
            HAStatisticsChart(
                bars: bars(series),
                colors: Dictionary(series.map { (name(of: $0), color(of: $0)) }) { first, _ in first },
                height: Self.chartHeight,
                timeZone: context.presenter.timeZone,
                unit: calendarUnit,
                axisLabel: axisLabel,
                valueUnit: unit,
                isOutlined: true,
                showsLegend: false,
                isStacked: isStacked
            )
        }
        if card.hidesLegend != true {
            HAEnergyChartLegend(
                items: ordered.enumerated().map { index, statistic in
                    HAEnergyChartLegendItem(
                        id: statistic.statisticId,
                        name: name(ofStatistic: statistic.statisticId),
                        color: color(ofStatistic: statistic.statisticId, index: index),
                        isLabelTappable: !DashboardStatisticMetadata.isExternal(statistic.statisticId)
                    )
                },
                hidden: $hidden,
                onLabelTap: { item in context.run(.moreInfo(entityId: item.id)) }
            )
        }
    }

    // MARK: - Drawing the series

    private func chartSeries(_ series: StatisticsGraphSeries) -> HAChartSeries {
        HAChartSeries(
            id: series.id,
            name: name(of: series),
            color: color(of: series),
            points: series.points.map { HAChartSeries.Point(date: $0.start, value: $0.value) },
            ranges: series.band.map { HAChartSeries.Range(date: $0.date, low: $0.low, high: $0.high) }
        )
    }

    /// One bar a period, each series' figure in it.
    private func bars(_ series: [StatisticsGraphSeries]) -> [HAStatisticsBar] {
        var byDate: [Date: [HAStatisticsBar.Contribution]] = [:]
        for line in series {
            for point in line.points {
                byDate[point.start, default: []].append(.init(name: name(of: line), value: point.value))
            }
        }
        return byDate.keys.sorted().map { HAStatisticsBar(date: $0, contributions: byDate[$0] ?? []) }
    }

    /// `Washer power (mean)`: the statistic's name and the figure.
    private func name(of series: StatisticsGraphSeries) -> String {
        "\(name(ofStatistic: series.statisticId)) (\(context.strings.statisticType(series.type)))"
    }

    private func color(of series: StatisticsGraphSeries) -> Color {
        let color = color(ofStatistic: series.statisticId, index: series.colorIndex)
        return series.isFaint ? color.opacity(0.5) : color
    }

    private func color(ofStatistic statisticId: String, index: Int) -> Color {
        let configured = card.entities.first { $0.entity == statisticId }?.color
        return DashboardColor.color(named: configured) ?? .haGraph(index)
    }

    /// The configured name, the entity's, what the recorder calls it, or its id.
    private func name(ofStatistic statisticId: String) -> String {
        let entity = context.states.entity(statisticId)
        if let configured = card.entities.first(where: { $0.entity == statisticId })?.name,
           let name = context.presenter.text(configured, defaultParts: [], entityId: statisticId, entity: entity) {
            return name
        }
        if let entity {
            return context.presenter.name(entityId: statisticId, entity: entity)
        }
        return metadata[statisticId]?.name ?? statisticId
    }

    /// The configured unit, or the one every statistic shares: an entity's own, or what the
    /// recorder keeps it in.
    private var unit: String? {
        if let unit = card.unit {
            return unit
        }
        let units = Set(statisticIds.map { statisticId in
            context.states.entity(statisticId)
                .flatMap { DashboardEntityAttributes($0).string("unit_of_measurement") }
                ?? metadata[statisticId]?.unit ?? ""
        })
        return units.count == 1 ? units.first.flatMap { $0.isEmpty ? nil : $0 } : nil
    }

    /// Each entity's reading now, which a line ends on when its statistics are recent.
    private var currentValues: [String: Double] {
        // A configuration can name an entity twice.
        Dictionary(statisticIds.compactMap { statisticId in
            context.states.entity(statisticId).flatMap { Double($0.state) }.map { (statisticId, $0) }
        }, uniquingKeysWith: { first, _ in first })
    }

    private var calendarUnit: Calendar.Component {
        switch period {
        case .fiveMinutes: .minute
        case .day: .day
        case .week: .weekOfYear
        case .month: .month
        case .hour, .auto, .unknown: .hour
        }
    }

    private func axisLabel(_ date: Date) -> String {
        context.presenter.axisText(date, spanning: days * 86400)
    }

    private func isAxisLabelEmphasized(_ date: Date) -> Bool {
        context.presenter.isAxisTextEmphasized(date, spanning: days * 86400)
    }

    // MARK: - Reading

    private func start(at now: Date) -> Date {
        now.addingTimeInterval(-(24 * days + 1) * 3600)
    }

    private func openHistory() {
        let address = HistoryPageAddress(entityIds: statisticIds, start: start(at: fixedNow ?? Date()))
        context.perform(.navigate(path: address.address(panel: .history)))
    }

    private func load() async {
        let now = fixedNow ?? Date()
        let loaded = await context.loadStatisticsDuringPeriod(DashboardStatisticsRequest(
            statisticIds: statisticIds,
            start: start(at: now),
            period: period,
            types: types
        ))
        guard !Task.isCancelled else {
            return
        }
        statistics = loaded ?? [:]
        readAt = now
    }

    /// The chart's height on a card.
    private static let chartHeight: CGFloat = 200
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: """
    type: statistics-graph
    title: Temperature
    days_to_show: 7
    period: day
    entities:
      - sensor.living_room_temperature
    """))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
