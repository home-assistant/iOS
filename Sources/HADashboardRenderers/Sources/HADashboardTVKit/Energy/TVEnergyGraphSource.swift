#if os(tvOS)
import SwiftUI

/// Makes the graphs of the energy cards from the statistics their collection read.
@MainActor
struct TVEnergyGraphSource {
    let card: HADashboardEnergyCard
    let collection: TVEnergyCollection
    let data: TVEnergyData
    let preferences: EnergyDashboardPreferences
    let writer: TVEnergyWriter
    let theme: ResolvedTheme

    private struct Line {
        let id: String
        let name: String
        let color: Color
        let points: [EnergyChartPoint]
        /// What it comes to, beside its name.
        var total: String?
    }

    private var words: TVEnergyStrings {
        writer.strings
    }

    /// Whether the card, or else the collection, puts the sources of a kind together.
    private var combines: Bool {
        card.options.combinesSources ?? collection.combinesSources ?? false
    }

    /// `energy-usage-graph`: where the electricity the home used came from, and under nothing what went to the
    /// grid and into the batteries.
    var usage: TVEnergyGraphContent {
        let usage = EnergyUsageGraph(
            preferences: preferences,
            changes: data.changes,
            compareChanges: data.compareChanges,
            info: data.info,
            combine: combines
        )
        let lines = usage.series.map { series in
            Line(
                id: series.id,
                name: writer.text(series.label),
                color: theme.color(series.kind, index: series.colorIndex),
                points: series.points
            )
        }
        var summary: [String] = []
        if let total = usage.totalConsumption, total > 0 {
            summary.append(words.total(writer.amount(total, unit: "kWh")))
        }
        if let cost = usage.netCost, writer.context.currency != nil {
            summary.append(words.netCost(writer.money(cost)))
        }
        return content(lines, unit: "kWh", summary: summary.isEmpty ? nil : summary.joined(separator: " · "))
    }

    /// `energy-solar-graph`, `energy-gas-graph` and `energy-water-graph`: a bar for each source, piled up.
    func resource(_ kind: EnergySourceKind) -> TVEnergyGraphContent {
        let sources: [(statistic: String, name: String?)] = switch kind {
        case .solar: preferences.solarSources.map { ($0.statistic, $0.name) }
        case .gas: preferences.gasSources.map { ($0.statistic, $0.name) }
        default: preferences.waterSources.map { ($0.statistic, $0.name) }
        }
        let statistics = sources.map(\.statistic)
        let (unit, category, word): (String, EnergySourcesTableCategory, String) = switch kind {
        case .solar: ("kWh", .solar, words.solar)
        case .gas: (data.unit(of: statistics, fallback: "m³"), .gas, words.gas)
        default: (data.unit(of: statistics, fallback: "L"), .water, words.water)
        }
        func name(_ name: String) -> String {
            kind == .solar ? words.production(name) : name
        }
        var lines = sources.enumerated().map { index, source in
            Line(
                id: source.statistic,
                name: name(source.name ?? writer.text(.statistic(source.statistic))),
                color: theme.color(category, index: index),
                points: (data.changes.byStatistic[source.statistic] ?? []).map {
                    EnergyChartPoint(start: $0.start, value: $0.value)
                }
            )
        }
        if combines, lines.count > 1 {
            let byStart = data.changes.byStart(statistics)
            lines = [Line(
                id: kind.rawValue,
                name: name(word),
                color: theme.color(category),
                points: byStart.keys.sorted().map { EnergyChartPoint(start: $0, value: byStart[$0] ?? 0) }
            )]
        }
        let total = writer.amount(data.changes.total(statistics), unit: unit)
        return content(lines, unit: unit, summary: kind == .solar ? words.totalProduced(total) : words.total(total))
    }

    /// `energy-devices-detail-graph`: what each device used, and what the home used beside them.
    var devices: TVEnergyGraphContent {
        let detail = EnergyDevicesDetail(
            preferences: preferences,
            changes: data.changes,
            compareChanges: data.compareChanges,
            maxDevices: card.options.maxDevices
        )
        let series = detail.devices + [detail.untracked, detail.overReported].compactMap { $0 }
        return content(series.map { series in
            Line(
                id: series.statistic ?? "\(series.label)",
                name: writer.text(series.label),
                color: theme.deviceColor(series.paletteIndex),
                points: series.points,
                total: writer.amount(series.points.reduce(0) { $0 + $1.value }, unit: "kWh")
            )
        }, unit: "kWh")
    }

    private func content(_ lines: [Line], unit: String, summary: String? = nil) -> TVEnergyGraphContent {
        let drawn = lines.filter { $0.points.contains { $0.value != 0 } }
        let period = HADashboardStatisticsGraphPeriod(collection.period)
        let interval = DateInterval(start: collection.range.start, end: collection.range.end)
        let latest = drawn.flatMap { $0.points.map(\.start) }.max()
        return TVEnergyGraphContent(
            title: card.options.title,
            summary: drawn.isEmpty ? nil : summary,
            graph: TVGraph(
                interval: interval,
                plots: drawn.isEmpty ? [] : [TVGraph.Plot(
                    id: card.kind.rawValue,
                    unit: unit,
                    kind: .bars(period.component, isStacked: true),
                    series: drawn.map { line in
                        TVGraph.Series(id: line.id, name: line.name, color: line.color, points: line.points.map {
                            TVGraph.Point(date: $0.start, value: $0.value)
                        })
                    },
                    // One series needs no legend, as in the frontend's charts.
                    legend: drawn.count < 2 ? [] : drawn.map {
                        TVGraph.LegendItem(id: $0.id, name: $0.name, color: $0.color, value: $0.total)
                    },
                    fractionDigits: 2
                )],
                step: period.duration,
                // In the middle of the last bar there is.
                latest: latest?.addingTimeInterval(period.duration / 2)
            ),
            emptyText: words.noData
        )
    }
}
#endif
