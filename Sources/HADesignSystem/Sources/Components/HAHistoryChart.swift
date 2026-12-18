#if !os(watchOS)
import Charts
import HAIconic
import SwiftUI

/// A line chart of one or more numeric histories over time. The SwiftUI counterpart of the
/// frontend's `state-history-chart-line`.
///
/// Swift Charts does the drawing; what this adds is the frontend's defaults — the stepped
/// interpolation a sensor's history wants, the optional fill under a lone series, and a legend that
/// only appears when there is more than one line to tell apart.
public struct HAHistoryChart: View {
    @Environment(\.locale) private var locale
    private let series: [HAChartSeries]
    private let isStepped: Bool
    private let showsArea: Bool
    private let height: CGFloat
    private let timeZone: TimeZone
    private let unit: String?
    private let axisLabel: ((Date) -> String)?
    private let isAxisLabelEmphasized: ((Date) -> Bool)?
    private let domain: ClosedRange<Date>?
    private let approximateTickCount: Int
    private let legendValues: [String: String]?
    private let onLegendLabel: ((HAChartSeries) -> Void)?
    /// The series the user switched off in the legend.
    @State private var hiddenSeries: Set<String> = []

    /// - Parameters:
    ///   - isStepped: Holds each reading until the next one, which is how a sensor actually behaved
    ///     between samples. Straight interpolation would imply readings nobody took.
    ///   - showsArea: Fills under the line. The frontend does this for a single series only, since
    ///     overlapping fills hide each other.
    ///   - timeZone: Which zone the axis labels are written in. Taken explicitly because Swift
    ///     Charts formats an automatic date axis in the *system's* zone and does not consult the
    ///     environment's, so a chart left to itself reads differently on differently-configured
    ///     machines.
    ///   - unit: Written over the value axis, as the frontend names the axis after the unit.
    ///   - axisLabel: Writes a time of the axis, for a caller that knows how its user wants times
    ///     written. Left out, the locale's hours and minutes.
    ///   - isAxisLabelEmphasized: Whether a time of the axis is written in bold, as the frontend
    ///     writes where a day begins.
    ///   - domain: The stretch the time axis runs over, when it is not the readings' own: a page
    ///     that shows a stretch of time shows all of it.
    ///   - approximateTickCount: About how many round times the axis marks.
    ///   - legendValues: Turns the legend into the frontend's panel legend, by series: a toggle
    ///     that hides the series, its name and this value (its reading now), shown even for one
    ///     series.
    ///   - onLegendLabel: A tap on a series' name in that legend, which the frontend answers with
    ///     the entity's details.
    public init(
        series: [HAChartSeries],
        isStepped: Bool = true,
        showsArea: Bool = false,
        height: CGFloat = 160,
        timeZone: TimeZone = .current,
        unit: String? = nil,
        axisLabel: ((Date) -> String)? = nil,
        isAxisLabelEmphasized: ((Date) -> Bool)? = nil,
        domain: ClosedRange<Date>? = nil,
        approximateTickCount: Int = 5,
        legendValues: [String: String]? = nil,
        onLegendLabel: ((HAChartSeries) -> Void)? = nil
    ) {
        self.legendValues = legendValues
        self.onLegendLabel = onLegendLabel
        self.domain = domain
        self.approximateTickCount = approximateTickCount
        self.series = series
        self.isStepped = isStepped
        self.showsArea = showsArea
        self.height = height
        self.timeZone = timeZone
        self.unit = unit
        self.axisLabel = axisLabel
        self.isAxisLabelEmphasized = isAxisLabelEmphasized
    }

    /// The round times the time axis marks: the span of every series, split as ECharts would.
    private var timeMarks: [Date] {
        let dates = series.flatMap(\.points).map(\.date)
        guard let first = domain?.lowerBound ?? dates.min(), let last = domain?.upperBound ?? dates.max() else {
            return []
        }
        return HATimeAxisTicks.dates(from: first, to: last, timeZone: timeZone, approximateCount: approximateTickCount)
    }

    private static var gridLine: Color { Color(uiColor: .separator) }

    /// The value axis: round bounds around the readings and a mark at each round step.
    private var valueAxis: HAValueAxis {
        HAValueAxis(
            values: visibleSeries.flatMap(\.points).map(\.value)
                + visibleSeries.flatMap(\.ranges).flatMap { [$0.low, $0.high] }
        )
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Chart {
                ForEach(visibleSeries) { line in
                    // The frontend's band between a statistic's lowest and highest.
                    ForEach(line.ranges) { range in
                        AreaMark(
                            x: .value("Time", range.date),
                            yStart: .value("Low", range.low),
                            yEnd: .value("High", range.high),
                            series: .value("Series", "\(line.id)-range")
                        )
                        .foregroundStyle(line.color.opacity(0.2))
                        .interpolationMethod(.linear)
                    }
                    ForEach(line.points) { point in
                        if showsArea, series.count == 1 {
                            AreaMark(x: .value("Time", point.date), y: .value("Value", point.value))
                                .foregroundStyle(line.color.opacity(0.2))
                                .interpolationMethod(isStepped ? .stepEnd : .linear)
                        }
                        // `series:` keeps each history a line of its own. Without it the marks
                        // merge into one series, which joins the last point of one reading to the
                        // first of the next and paints them all the same colour.
                        LineMark(
                            x: .value("Time", point.date),
                            y: .value("Value", point.value),
                            series: .value("Series", line.id)
                        )
                        .foregroundStyle(line.color)
                        // `lineStyle: { width: 1.5 }`, as every line of the frontend's charts.
                        .lineStyle(StrokeStyle(lineWidth: 1.5))
                        .interpolationMethod(isStepped ? .stepEnd : .linear)
                    }
                }
            }
            .chartLegend(.hidden)
            .modify { chart in
                if let domain {
                    chart.chartXScale(domain: domain)
                } else {
                    chart
                }
            }
            // The frontend's value axis starts near the readings, not at zero, and is on the
            // leading side; its grid is drawn in full lines.
            .chartYScale(domain: valueAxis.lowerBound ... valueAxis.upperBound)
            .chartYAxis {
                AxisMarks(position: .leading, values: valueAxis.marks) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                        .foregroundStyle(Self.gridLine)
                    AxisValueLabel()
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .label))
                }
            }
            .chartXAxis {
                AxisMarks(values: timeMarks) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                        .foregroundStyle(Self.gridLine)
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(
                                axisLabel?(date)
                                    ?? date
                                    .formatted(Date.FormatStyle(locale: locale, timeZone: timeZone).hour().minute())
                            )
                            .font(.system(size: 12, weight: isAxisLabelEmphasized?(date) == true ? .bold : .regular))
                            .foregroundStyle(Color(uiColor: .label))
                        }
                    }
                }
            }
            .chartPlotStyle { plot in
                plot.border(Self.gridLine, width: 1)
            }
            .frame(height: height)
            .overlay(alignment: .topLeading) {
                if let unit {
                    // Over the top of the value axis, where the frontend names the axis.
                    Text(unit)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .label))
                        .fixedSize()
                        .padding(.leading, DesignSystem.Spaces.three)
                        .offset(y: -DesignSystem.Spaces.two)
                }
            }

            // Its own legend rather than the chart's, so a single series can omit it entirely and
            // the swatches match the line colours exactly.
            if legendValues != nil {
                panelLegend
            } else if series.count > 1 {
                FlowLayout(spacing: DesignSystem.Spaces.oneAndHalf) {
                    ForEach(series) { line in
                        HStack(spacing: DesignSystem.Spaces.half) {
                            Circle()
                                .fill(line.color)
                                .frame(width: 8, height: 8)
                            Text(line.name)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    /// The series still drawn: all but the ones switched off in the legend.
    private var visibleSeries: [HAChartSeries] {
        series.filter { !hiddenSeries.contains($0.id) }
    }

    /// The legend of the frontend's panels: each series with a toggle, its name and its value now.
    private var panelLegend: some View {
        FlowLayout(spacing: DesignSystem.Spaces.one, centersRows: true) {
            ForEach(series) { line in
                let isHidden = hiddenSeries.contains(line.id)
                HStack(spacing: DesignSystem.Spaces.half) {
                    Button {
                        if isHidden {
                            hiddenSeries.remove(line.id)
                        } else {
                            hiddenSeries.insert(line.id)
                        }
                    } label: {
                        MaterialDesignIconsImage(icon: isHidden ? .circleOutlineIcon : .checkCircleIcon, size: 18)
                            .foregroundStyle(isHidden ? Color(uiColor: .secondaryLabel) : line.color)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(line.name))
                    .accessibilityAddTraits(isHidden ? [] : .isSelected)
                    Button {
                        onLegendLabel?(line)
                    } label: {
                        HStack(spacing: DesignSystem.Spaces.half) {
                            Text(line.name)
                                .foregroundStyle(isHidden ? Color(uiColor: .secondaryLabel) : Color(uiColor: .label))
                                .lineLimit(1)
                            if let value = legendValues?[line.id] {
                                Text(value)
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                                    .lineLimit(1)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(onLegendLabel == nil)
                }
                .font(.system(size: 12))
                .frame(minHeight: 40)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DesignSystem.Spaces.oneAndHalf)
    }
}

/// Readings every hour from 2026-08-29 00:00 UTC, pinned so the chart draws the same way each run.
private let sampleStart = Date(timeIntervalSince1970: 1_787_961_600)

private func samplePoints(_ values: [Double]) -> [HAChartSeries.Point] {
    values.enumerated().map { index, value in
        .init(date: sampleStart.addingTimeInterval(Double(index) * 3600), value: value)
    }
}

#Preview("One series") {
    HAHistoryChart(
        series: [
            HAChartSeries(id: "t", name: "Temperature", points: samplePoints([18, 18.5, 19.4, 21, 22.3, 21.6, 20.1])),
        ],
        showsArea: true
    )
    .padding()
}

#Preview("Several series") {
    HAHistoryChart(series: [
        HAChartSeries(id: "t", name: "Temperature", points: samplePoints([18, 18.5, 19.4, 21, 22.3, 21.6, 20.1])),
        HAChartSeries(
            id: "h",
            name: "Humidity",
            color: .haSuccessColor,
            points: samplePoints([61, 60, 58, 55, 54, 56, 59])
        ),
    ])
    .padding()
}

extension HAHistoryChart: FrontendComponent {
    public static var frontendComponentName: String { "state-history-chart-line" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
