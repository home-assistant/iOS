#if !os(watchOS)
import Charts
import SwiftUI

/// A bar per period, each stacked by the sources that made it up. The SwiftUI counterpart of the
/// frontend's `chart/statistics-chart`.
///
/// Bars rather than a line because a statistic covers a *span*: a month's energy is a quantity for
/// that month, not a reading at its start, and a line between such points would imply values in
/// between that nobody measured.
public struct HAStatisticsChart: View {
    @Environment(\.locale) private var locale
    private let bars: [HAStatisticsBar]
    private let colors: [String: Color]
    private let height: CGFloat
    private let timeZone: TimeZone
    private let unit: Calendar.Component
    private let domain: ClosedRange<Date>?
    private let axisLabel: ((Date) -> String)?
    private let valueUnit: String?
    private let isOutlined: Bool
    private let showsLegend: Bool

    /// - Parameters:
    ///   - colors: Colour per contribution name, so a source keeps its colour across every bar.
    ///     Names without one fall back to the brand colour.
    ///   - timeZone: Which zone the axis labels are written in — explicit for the same reason
    ///     ``HAHistoryChart``'s is.
    ///   - unit: What each bar covers: an hour, a day, a month.
    ///   - domain: The stretch the axis runs over, so that a stretch with few bars still reads as
    ///     the whole of it. `nil` fits the axis to the bars.
    ///   - axisLabel: What a mark of the axis says. `nil` writes its day and month.
    ///   - valueUnit: Written over the value axis, as the frontend's energy charts name it.
    ///   - isOutlined: Draws a bar lighter, as the frontend's energy charts fill theirs at half
    ///     their colour inside a line of the full colour.
    ///   - showsLegend: Leave it out for a caller that draws its own, as the energy cards do.
    public init(
        bars: [HAStatisticsBar],
        colors: [String: Color] = [:],
        height: CGFloat = 160,
        timeZone: TimeZone = .current,
        unit: Calendar.Component = .day,
        domain: ClosedRange<Date>? = nil,
        axisLabel: ((Date) -> String)? = nil,
        valueUnit: String? = nil,
        isOutlined: Bool = false,
        showsLegend: Bool = true
    ) {
        self.valueUnit = valueUnit
        self.isOutlined = isOutlined
        self.showsLegend = showsLegend
        self.bars = bars
        self.colors = colors
        self.height = height
        self.timeZone = timeZone
        self.unit = unit
        self.domain = domain
        self.axisLabel = axisLabel
    }

    /// Every distinct contribution, in the order the bars first mention them, so the legend is
    /// stable rather than dictionary-ordered.
    private var contributionNames: [String] {
        var seen: Set<String> = []
        return bars.flatMap(\.contributions).map(\.name).filter { seen.insert($0).inserted }
    }

    private func color(for name: String) -> Color {
        colors[name] ?? .haPrimary
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Chart {
                ForEach(bars) { bar in
                    ForEach(bar.contributions) { contribution in
                        BarMark(
                            x: .value("Period", bar.date, unit: unit),
                            y: .value("Value", contribution.value)
                        )
                        // Swift Charts draws no line around a bar: the half fill stands for both.
                        .foregroundStyle(color(for: contribution.name).opacity(isOutlined ? 0.6 : 1))
                    }
                }
            }
            .chartLegend(.hidden)
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine()
                    AxisValueLabel()
                        .font(.system(size: 12))
                }
            }
            .padding(.top, valueUnit == nil ? 0 : DesignSystem.Spaces.two)
            .overlay(alignment: .topLeading) {
                if let valueUnit {
                    Text(valueUnit)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .label))
                        .padding(.leading, DesignSystem.Spaces.three)
                }
            }
            .modify { chart in
                if let domain {
                    chart.chartXScale(domain: domain)
                } else {
                    chart
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(
                                axisLabel?(date) ?? date.formatted(
                                    Date.FormatStyle(locale: locale, timeZone: timeZone)
                                        .day().month(.abbreviated)
                                )
                            )
                        }
                    }
                }
            }
            .frame(height: height)

            if showsLegend, contributionNames.count > 1 {
                FlowLayout(spacing: DesignSystem.Spaces.oneAndHalf) {
                    ForEach(contributionNames, id: \.self) { name in
                        HStack(spacing: DesignSystem.Spaces.half) {
                            Circle()
                                .fill(color(for: name))
                                .frame(width: 8, height: 8)
                            Text(name)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}

/// 2026-08-29 00:00 UTC, pinned so the bars land in the same places every run.
private let sampleStatisticsStart = Date(timeIntervalSince1970: 1_787_961_600)

private let sampleStatisticsBars: [HAStatisticsBar] = (0 ..< 5).map { day in
    HAStatisticsBar(
        date: sampleStatisticsStart.addingTimeInterval(Double(day) * 86400),
        contributions: [
            .init(name: "Grid", value: Double(8 + day)),
            .init(name: "Solar", value: Double(12 - day)),
        ]
    )
}

#Preview {
    HAStatisticsChart(
        bars: sampleStatisticsBars,
        colors: ["Grid": .haPrimary, "Solar": .haWarningColor],
        timeZone: TimeZone(identifier: "UTC") ?? .gmt
    )
    .padding()
}

extension HAStatisticsChart: FrontendComponent {
    public static var frontendComponentName: String { "statistics-chart" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
