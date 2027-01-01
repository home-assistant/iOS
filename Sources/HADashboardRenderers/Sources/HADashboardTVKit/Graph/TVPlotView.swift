#if os(tvOS)
import Charts
import SwiftUI

/// Draws the lines or bars of one unit.
struct TVPlotView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let plot: TVGraph.Plot
    let interval: DateInterval
    /// The room the values have at the start, which a timeline under the plot gives its names, so that
    /// a moment is at the same place in both.
    let gutter: CGFloat
    /// The moment being read.
    var marker: Date?
    var lineWidth: CGFloat = 4
    var tickCount = 4

    var body: some View {
        let domain = TVGraphScale.domain(of: plot)
        Chart {
            ForEach(plot.series) { series in
                marks(series)
            }
            if let marker {
                RuleMark(x: .value("Time", marker))
                    .foregroundStyle(theme.marker)
                    .lineStyle(StrokeStyle(lineWidth: 3))
                if plot.kind == .steps || plot.kind == .lines {
                    ForEach(plot.series) { series in
                        if let value = series.value(at: marker, kind: plot.kind) {
                            PointMark(x: .value("Time", marker), y: .value("Value", value))
                                .symbolSize(420)
                                .foregroundStyle(theme.marker)
                            PointMark(x: .value("Time", marker), y: .value("Value", value))
                                .symbolSize(220)
                                .foregroundStyle(series.color)
                        }
                    }
                }
            }
        }
        .chartXScale(domain: interval.start ... interval.end)
        .chartYScale(domain: domain, type: TVGraphScale.usesLogarithm(plot) ? .log : .linear)
        .chartXAxis {
            AxisMarks(values: ticks) { mark in
                AxisValueLabel {
                    if let date = mark.as(Date.self) {
                        Text(context.presenter.axisText(date, spanning: interval.duration))
                            .font(.system(size: 22))
                            .foregroundStyle(theme.color(.secondaryText))
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { mark in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1.5))
                    .foregroundStyle(theme.color(.primaryText).opacity(0.14))
                AxisValueLabel(horizontalSpacing: 0) {
                    if let value = mark.as(Double.self) {
                        Text(context.presenter.format(value, fractionDigits: TVGraphScale.fractionDigits(of: domain)))
                            .font(.system(size: 22).monospacedDigit())
                            .foregroundStyle(theme.color(.secondaryText))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .padding(.trailing, 14)
                            .frame(width: gutter, alignment: .trailing)
                    }
                }
            }
        }
        .chartPlotStyle { $0.clipped() }
        .chartLegend(.hidden)
        .environment(\.timeZone, context.presenter.timeZone)
    }

    /// Over a few days the axis writes the day of the week, which more than one mark a day would repeat.
    private var ticks: AxisMarkValues {
        let days = interval.duration / 86400
        return days > 2 && days <= 7 ? .stride(by: .day) : .automatic(desiredCount: tickCount)
    }

    @ChartContentBuilder
    private func marks(_ series: TVGraph.Series) -> some ChartContent {
        let isFlow = plot.kind == .flows
        ForEach(series.bands, id: \.date) { band in
            AreaMark(
                x: .value("Time", band.date),
                yStart: .value("Lowest", band.low),
                yEnd: .value("Highest", band.high),
                series: .value("Series", series.id + "-band")
            )
            .foregroundStyle(series.color.opacity(isFlow ? 0.8 : 0.18))
        }
        switch plot.kind {
        case .flows where !series.bands.isEmpty:
            RuleMark(y: .value("Nothing", 0))
                .foregroundStyle(.clear)
        case .steps, .lines, .flows:
            ForEach(Array(series.points.enumerated()), id: \.offset) { _, point in
                LineMark(
                    x: .value("Time", point.date),
                    y: .value("Value", point.value),
                    series: .value("Series", series.id)
                )
                .interpolationMethod(plot.kind == .steps ? .stepEnd : .linear)
                .lineStyle(StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                .foregroundStyle(series.color)
            }
        case .areas:
            ForEach(Array(series.points.enumerated()), id: \.offset) { _, point in
                AreaMark(
                    x: .value("Time", point.date),
                    y: .value("Value", point.value),
                    series: .value("Series", series.id),
                    stacking: .standard
                )
                .foregroundStyle(series.color.opacity(0.75))
            }
        case let .bars(component, isStacked):
            ForEach(Array(series.points.enumerated()), id: \.offset) { _, point in
                if isStacked {
                    bar(point, series: series, component: component)
                } else {
                    bar(point, series: series, component: component)
                        .position(by: .value("Series", series.id))
                }
            }
        }
    }

    private func bar(
        _ point: TVGraph.Point,
        series: TVGraph.Series,
        component: Calendar.Component
    ) -> some ChartContent {
        // The bar being read stands out from the others.
        let isRead = marker.map { series.point(at: $0) == point } ?? true
        return BarMark(
            x: .value("Time", point.date, unit: component),
            y: .value("Value", point.value),
            width: .ratio(0.62)
        )
        .cornerRadius(4)
        .foregroundStyle(series.color.opacity(isRead ? 1 : 0.45))
    }
}

private extension TVGraph.Series {
    func point(at date: Date) -> TVGraph.Point? {
        points.last { $0.date <= date }
    }
}
#endif
