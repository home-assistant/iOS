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
    private let options: DashboardHistoryChartOptions
    /// What the charts are drawn from, worked out once for what was read rather than again each
    /// time the states move.
    @State private var model: Model?

    /// - Parameters:
    ///   - history: the states each entity went through, oldest first.
    ///   - interval: the stretch of time the charts span.
    ///   - options: how a card's configuration draws them, the page's way by default.
    public init(
        entityIds: [String],
        history: [String: [DashboardHistoryPoint]],
        interval: DateInterval,
        now: Date,
        options: DashboardHistoryChartOptions = DashboardHistoryChartOptions()
    ) {
        self.entityIds = entityIds
        self.history = history
        self.interval = interval
        self.now = now
        self.options = options
    }

    public var body: some View {
        charts(model ?? makeModel())
            .onAppear {
                model = makeModel()
            }
            .onChange(of: modelKey) { _ in
                model = makeModel()
            }
            // `now` moves when the reading is asked for, and the reading comes after it.
            .onChange(of: history) { _ in
                model = makeModel()
            }
    }

    /// What the charts span, and for what.
    private var modelKey: String {
        "\(entityIds)|\(interval.start.timeIntervalSince1970)|\(interval.end.timeIntervalSince1970)|"
            + "\(now.timeIntervalSince1970)"
    }

    private struct Model {
        let timelineRows: [HAHistoryTimeline.Row]
        let lines: [Line]
    }

    private func makeModel() -> Model {
        let groups = HistoryChartGroups(entityIds: entityIds, splitsDeviceClasses: options.splitsDeviceClasses) {
            context.states.entity($0)
        }
        return Model(timelineRows: timelineRows(groups.timeline), lines: groups.lines.compactMap(line))
    }

    @ViewBuilder
    private func charts(_ model: Model) -> some View {
        let timelineRows = model.timelineRows
        let lines = model.lines
        if timelineRows.isEmpty, lines.isEmpty {
            HAEmptyStateView(icon: .chartLineIcon, description: context.strings.historyEmpty)
        } else {
            // `state-history-charts`: the timeline first, then a line chart per unit, each after
            // the first under a 2-point rule, full width rather than on cards.
            // Lazily: a chart off the screen is not drawn.
            LazyVStack(alignment: .leading, spacing: .zero) {
                if !timelineRows.isEmpty {
                    HAHistoryTimeline(
                        rows: timelineRows,
                        rowHeight: Self.timelineBarHeight,
                        showsNames: options.showsNames,
                        showsSegmentLabels: true,
                        showsAxis: true,
                        cornerRadius: .zero,
                        showsTrack: false,
                        timeZone: context.presenter.timeZone,
                        axisLabel: axisLabel,
                        isAxisLabelEmphasized: isAxisLabelEmphasized,
                        domain: interval.start ... end,
                        approximateTickCount: options.approximateTickCount,
                        namesBelowBars: !options.namesBesideTimeline,
                        namesBesideBars: options.namesBesideTimeline
                    )
                }
                ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                    if index > 0 || !timelineRows.isEmpty {
                        Rectangle()
                            .fill(Color.haDivider)
                            .frame(height: 2)
                            .padding(.top, DesignSystem.Spaces.two)
                    }
                    HAHistoryChart(
                        series: line.series,
                        isStepped: true,
                        height: Self.chartHeight,
                        timeZone: context.presenter.timeZone,
                        unit: line.unit,
                        axisLabel: axisLabel,
                        isAxisLabelEmphasized: isAxisLabelEmphasized,
                        domain: interval.start ... end,
                        approximateTickCount: options.approximateTickCount,
                        legendValues: line.values,
                        onLegendLabel: { series in context.run(.moreInfo(entityId: series.id)) },
                        minimumValue: options.minimumValue,
                        maximumValue: options.maximumValue,
                        fitsValues: options.fitsValues,
                        isLogarithmic: options.isLogarithmic,
                        showsLegend: options.showsNames
                    )
                    .padding(.top, DesignSystem.Spaces.one)
                }
            }
        }
    }

    /// Where the charts stop: now, for a stretch that runs into the future. One that is all ahead is
    /// drawn whole, with nothing in it.
    private var end: Date {
        now > interval.start ? min(now, interval.end) : interval.end
    }

    private func axisLabel(_ date: Date) -> String {
        context.presenter.axisText(date, spanning: interval.duration)
    }

    private func isAxisLabelEmphasized(_ date: Date) -> Bool {
        context.presenter.isAxisTextEmphasized(date, spanning: interval.duration)
    }

    private func name(of entityId: String) -> String {
        if let name = options.names[entityId] {
            return name
        }
        return context.states.entity(entityId)
            .map { context.presenter.name(entityId: entityId, entity: $0) } ?? entityId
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
        let id: String
        let unit: String?
        let series: [HAChartSeries]
        /// Each series' reading now, for the legend.
        let values: [String: String]
    }

    /// A line chart of one unit's entities. The reading each has now carries its line on to the
    /// end of the chart.
    private func line(_ group: HistoryChartGroups.Line) -> Line? {
        let series = group.entityIds.enumerated().compactMap { index, entityId -> HAChartSeries? in
            // A busy sensor sends far more readings than the chart has points across.
            let points = HistoryThinning.thin((history[entityId] ?? []).compactMap { point in
                Double(point.state).map { HAChartSeries.Point(date: point.date, value: $0) }
            }) { $0.value }
            guard let last = points.last else {
                return nil
            }
            return HAChartSeries(
                id: entityId,
                name: name(of: entityId),
                color: options.colors[entityId] ?? .haGraph(index),
                points: points + [HAChartSeries.Point(date: end, value: last.value)]
            )
        }
        let values = Dictionary(uniqueKeysWithValues: series.compactMap { line -> (String, String)? in
            context.states.entity(line.id).map { (line.id, context.presenter.stateText($0)) }
        })
        return series.isEmpty ? nil : Line(
            id: group.entityIds.joined(separator: ","),
            unit: group.unit,
            series: series,
            values: values
        )
    }

    /// `max(width / 2, 200)`, which on a phone is 200.
    private static let chartHeight: CGFloat = 200
    /// `bars 20px`, in rows of 64 with the name under the bar.
    private static let timelineBarHeight: CGFloat = 20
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
