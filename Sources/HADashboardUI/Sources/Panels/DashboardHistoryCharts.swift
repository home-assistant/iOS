import HAKit
import SwiftUI

/// The charts of the history page: a line chart for each unit the entities that read a number
/// are in, and one timeline of the states the others went through, as the frontend's
/// `state-history-charts` splits them (``HistoryChartGroups``).
public struct DashboardHistoryCharts: View {
    @EnvironmentObject private var context: DashboardContext

    private let entityIds: [String]
    private let history: [String: [DashboardHistoryPoint]]
    private let interval: DateInterval
    private let now: Date

    /// - Parameters:
    ///   - history: the states each entity went through, oldest first.
    ///   - interval: the stretch of time the charts span.
    public init(entityIds: [String], history: [String: [DashboardHistoryPoint]], interval: DateInterval, now: Date) {
        self.entityIds = entityIds
        self.history = history
        self.interval = interval
        self.now = now
    }

    public var body: some View {
        let groups = HistoryChartGroups(entityIds: entityIds) { context.states.entity($0) }
        let timelineRows = timelineRows(groups.timeline)
        let lines = groups.lines.compactMap(line)
        if timelineRows.isEmpty, lines.isEmpty {
            HAEmptyStateView(icon: .chartLineIcon, description: context.strings.historyEmpty)
        } else {
            VStack(spacing: DesignSystem.Spaces.two) {
                if !timelineRows.isEmpty {
                    HACard {
                        HAHistoryTimeline(
                            rows: timelineRows,
                            showsNames: true,
                            showsSegmentLabels: true,
                            showsAxis: true,
                            // The frontend's chart draws its bands square and leaves a gap empty.
                            cornerRadius: .zero,
                            showsTrack: false,
                            timeZone: context.presenter.timeZone,
                            axisLabel: axisLabel,
                            isAxisLabelEmphasized: isAxisLabelEmphasized,
                            domain: interval.start ... interval.end,
                            approximateTickCount: Self.tickCount
                        )
                        .padding(DesignSystem.Spaces.two)
                    }
                }
                ForEach(lines, id: \.unit) { line in
                    HACard {
                        HAHistoryChart(
                            series: line.series,
                            isStepped: false,
                            height: Self.chartHeight,
                            timeZone: context.presenter.timeZone,
                            unit: line.unit,
                            axisLabel: axisLabel,
                            isAxisLabelEmphasized: isAxisLabelEmphasized,
                            domain: interval.start ... interval.end,
                            approximateTickCount: Self.tickCount
                        )
                        .padding(DesignSystem.Spaces.two)
                    }
                }
            }
        }
    }

    /// Where the charts stop: now, for a stretch that runs into the future.
    private var end: Date {
        min(now, interval.end)
    }

    private func axisLabel(_ date: Date) -> String {
        context.presenter.axisText(date, spanning: interval.duration)
    }

    private func isAxisLabelEmphasized(_ date: Date) -> Bool {
        context.presenter.isAxisTextEmphasized(date, spanning: interval.duration)
    }

    private func name(of entityId: String) -> String {
        context.states.entity(entityId).map { context.presenter.name(entityId: entityId, entity: $0) } ?? entityId
    }

    private func timelineRows(_ entityIds: [String]) -> [HAHistoryTimeline.Row] {
        entityIds.compactMap { entityId in
            guard let entity = context.states.entity(entityId), let points = history[entityId], !points.isEmpty else {
                return nil
            }
            return HAHistoryTimeline.Row(
                id: entityId,
                name: name(of: entityId),
                segments: points.enumerated().map { index, point in
                    HATimelineSegment(
                        start: point.date,
                        end: index + 1 < points.count ? points[index + 1].date : end,
                        label: context.presenter.stateName(point.state, of: entity),
                        color: HistoryTimelineColor.color(forState: point.state, of: entity)
                    )
                }
            )
        }
    }

    private struct Line {
        let unit: String?
        let series: [HAChartSeries]
    }

    /// A line chart of one unit's entities. The reading each has now carries its line on to the
    /// end of the chart.
    private func line(_ group: HistoryChartGroups.Line) -> Line? {
        let series = group.entityIds.enumerated().compactMap { index, entityId -> HAChartSeries? in
            let points = (history[entityId] ?? []).compactMap { point in
                Double(point.state).map { HAChartSeries.Point(date: point.date, value: $0) }
            }
            guard let last = points.last else {
                return nil
            }
            return HAChartSeries(
                id: entityId,
                name: name(of: entityId),
                color: Self.palette[index % Self.palette.count].color,
                points: points + [HAChartSeries.Point(date: end, value: last.value)]
            )
        }
        return series.isEmpty ? nil : Line(unit: group.unit, series: series)
    }

    /// The frontend's chart colours, one line after the other.
    private static var palette: [FrontendColors] {
        [.color1, .color2, .color3, .color4, .color5, .color6, .color7, .color8, .color9, .color10]
    }

    private static let chartHeight: CGFloat = 220
    /// Fewer round times than a card's chart marks: a page's stretch is written with its dates.
    private static let tickCount = 3
}

#Preview {
    let now = Date()
    DashboardHistoryCharts(
        entityIds: ["sensor.living_room_temperature", "light.kitchen"],
        history: [
            "sensor.living_room_temperature": [
                DashboardHistoryPoint(date: now.addingTimeInterval(-7200), state: "20.5"),
                DashboardHistoryPoint(date: now.addingTimeInterval(-3600), state: "21.2"),
            ],
            "light.kitchen": [
                DashboardHistoryPoint(date: now.addingTimeInterval(-7200), state: "off"),
                DashboardHistoryPoint(date: now.addingTimeInterval(-1800), state: "on"),
            ],
        ],
        interval: DateInterval(start: now.addingTimeInterval(-7200), end: now),
        now: now
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
