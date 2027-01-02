#if os(tvOS)
import SwiftUI

extension TVGraph {
    /// The graph of a `statistics-graph` card: one plot, whose series the runtime makes of the
    /// recorder's figures as the frontend does (``StatisticsGraphSeries``).
    @MainActor
    static func statistics(
        _ statistics: [String: [DashboardStatisticsPoint]],
        metadata: [String: DashboardStatisticMetadata],
        of card: HADashboardStatisticsGraphCard,
        types: [HADashboardStatisticType],
        period: HADashboardStatisticsGraphPeriod,
        in interval: DateInterval,
        context: DashboardContext,
        theme: ResolvedTheme
    ) -> TVGraph {
        let presenter = context.presenter
        // The recorder's periods start at the server's midnight, whatever zone dates are written in.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = presenter.wording.timeZone.flatMap(TimeZone.init(identifier:)) ?? presenter.timeZone
        let statisticIds = card.entities.map(\.entity)
        let ordered = statisticIds.compactMap { id in statistics[id].map { (statisticId: id, points: $0) } }
        let kind = kind(of: card, period: period)
        let made = StatisticsGraphSeries.make(
            statistics: ordered,
            types: types,
            isLine: kind == .lines || kind == .areas,
            isStacked: card.chartType == .lineStack || card.chartType == .barStack,
            currentValues: Dictionary(statisticIds.compactMap { id in
                context.states.entity(id).flatMap { Double($0.state) }.map { (id, $0) }
            }) { first, _ in first },
            now: interval.end
        )
        func name(_ id: String) -> String {
            let entity = context.states.entity(id)
            return presenter.text(
                card.entities.first { $0.entity == id }?.name,
                defaultParts: [],
                entityId: id,
                entity: entity
            ) ?? entity.map { presenter.name(entityId: id, entity: $0) } ?? metadata[id]?.name ?? id
        }
        func color(_ id: String, _ index: Int) -> Color {
            theme.color(named: card.entities.first { $0.entity == id }?.color) ?? theme.graphColor(index)
        }

        // Only what tells one line from another: which figure it is, where a statistic has several.
        let hasSeveralFigures = Set(made.map(\.type)).count > 1
        let series = made.map { line in
            let color = color(line.statisticId, line.colorIndex)
            return Series(
                id: line.id,
                name: hasSeveralFigures
                    ? "\(name(line.statisticId)) (\(context.strings.statisticType(line.type)))"
                    : name(line.statisticId),
                color: line.isFaint ? color.opacity(0.5) : color,
                points: line.points.map { Point(date: $0.start, value: $0.value) },
                bands: line.band.map { Band(date: $0.date, low: $0.low, high: $0.high) }
            )
        }
        let units = Set(statisticIds.map { id in
            context.states.entity(id)?.attributes.dictionary["unit_of_measurement"] as? String ?? metadata[id]?.unit
        })
        let plot = Plot(
            id: statisticIds.joined(separator: ","),
            unit: card.unit ?? (units.count == 1 ? units.first ?? nil : nil),
            kind: kind,
            series: series,
            bounds: Bounds(
                minimum: card.minYAxis,
                maximum: card.maxYAxis,
                fitsValues: card.fitsYData == true,
                isLogarithmic: card.usesLogarithmicScale == true
            ),
            legend: card.hidesLegend == true ? [] : ordered.enumerated().map { index, statistic in
                LegendItem(
                    id: statistic.statisticId,
                    name: name(statistic.statisticId),
                    color: color(statistic.statisticId, index)
                )
            }
        )
        guard case .bars = kind, let whole = wholePeriods(of: series, period: period, calendar: calendar) else {
            return TVGraph(
                interval: interval,
                plots: series.isEmpty ? [] : [plot],
                step: max(period.duration, interval.duration / 96)
            )
        }
        // From the middle of one bar to the middle of the next.
        var graph = TVGraph(
            interval: whole,
            plots: [plot],
            step: period.duration,
            latest: whole.end.addingTimeInterval(-period.duration / 2)
        )
        if period == .month {
            graph.months = calendar
            graph.latest = graph.moment(whole.end, movedBy: 0)
        }
        return graph
    }

    /// From the start of the first bar to the end of the last, so that neither is cut.
    private static func wholePeriods(
        of series: [Series],
        period: HADashboardStatisticsGraphPeriod,
        calendar: Calendar
    ) -> DateInterval? {
        let dates = series.flatMap { $0.points.map(\.date) }
        guard let first = dates.min(), let last = dates.max() else {
            return nil
        }
        // Months are not all as long.
        let end = period == .month ? calendar.date(byAdding: .month, value: 1, to: last) : nil
        return DateInterval(start: first, end: end ?? last.addingTimeInterval(period.duration))
    }

    private static func kind(
        of card: HADashboardStatisticsGraphCard,
        period: HADashboardStatisticsGraphPeriod
    ) -> Kind {
        switch card.chartType {
        case .bar: .bars(period.component, isStacked: false)
        case .barStack: .bars(period.component, isStacked: true)
        case .lineStack: .areas
        case .line, .unknown, nil: .lines
        }
    }
}

extension HADashboardStatisticsGraphPeriod {
    var component: Calendar.Component {
        switch self {
        case .fiveMinutes: .minute
        case .day: .day
        case .week: .weekOfYear
        case .month: .month
        case .hour, .auto, .unknown: .hour
        }
    }

    /// About how long a period is.
    var duration: TimeInterval {
        switch self {
        case .fiveMinutes: 300
        case .day: 86400
        case .week: 604_800
        case .month: 2_629_800
        case .hour, .auto, .unknown: 3600
        }
    }
}
#endif
