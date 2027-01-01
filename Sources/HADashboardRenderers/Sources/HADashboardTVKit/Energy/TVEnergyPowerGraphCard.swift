#if os(tvOS)
import SwiftUI

/// The `power-sources-graph` card: the power of the sun, the batteries and the grid over the period, piled up,
/// and a line for what the home used.
struct TVEnergyPowerGraphCard: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject var collection: TVEnergyCollection
    @ObservedObject var states: DashboardStateStore

    let card: HADashboardEnergyCard

    init(card: HADashboardEnergyCard, collection: TVEnergyCollection, states: DashboardStateStore) {
        self.card = card
        self.collection = collection
        self.states = states
    }

    var body: some View {
        if let power = collection.power {
            TVEnergyGraphCard(content: TVEnergyGraphContent(
                title: card.options.title,
                graph: graph(power),
                emptyText: strings.energy.noData
            ))
        } else {
            TVMessageCardView(
                title: card.options.title,
                message: collection.hasPowerFailed ? strings.energy.failed : context.strings.statisticsLoading
            )
        }
    }

    private func graph(_ power: [String: [DashboardStatisticsPoint]]) -> TVGraph {
        let range = collection.range
        let now = Date()
        let profile = EnergyPowerProfile(
            preferences: context.energyPreferences,
            statistics: power,
            now: range.start <= now && now <= range.end
                ? (now, { EnergyLiveReading.watts(states.entity($0)).map { $0 / 1000 } }) : nil
        )
        let duration = collection.powerPeriod.duration
        guard !profile.isEmpty else {
            return TVGraph(interval: DateInterval(start: range.start, end: range.end), plots: [], step: duration)
        }
        let series = Self.series(of: profile, name: name, color: { theme.color($0) }) + [TVGraph.Series(
            id: "usage",
            name: strings.energy.used,
            color: theme.color(.primaryText),
            points: profile.usage.map { TVGraph.Point(date: $0.start, value: $0.value) }
        )]
        return TVGraph(
            interval: DateInterval(start: range.start, end: range.end),
            plots: [TVGraph.Plot(
                id: card.kind.rawValue,
                unit: "kW",
                kind: .flows,
                series: series,
                legend: card.options.showsLegend == false ? [] : series.map {
                    TVGraph.LegendItem(id: $0.id, name: $0.name, color: $0.color)
                },
                fractionDigits: 2
            )],
            step: max(duration, 900),
            latest: profile.usage.last?.start
        )
    }

    /// Piles the series up, over nothing and under it. One that was never anything is left out.
    static func series(
        of profile: EnergyPowerProfile,
        name: (EnergySourcesTableCategory) -> String,
        color: (EnergySourcesTableCategory) -> Color
    ) -> [TVGraph.Series] {
        var over = [Double](repeating: 0, count: profile.usage.count)
        var under = over
        return profile.series.compactMap { series in
            guard series.points.contains(where: { $0.value != 0 }) else {
                return nil
            }
            let bands = series.points.enumerated().map { index, point in
                if point.value >= 0 {
                    defer { over[index] += point.value }
                    return TVGraph.Band(date: point.start, low: over[index], high: over[index] + point.value)
                }
                defer { under[index] += point.value }
                return TVGraph.Band(date: point.start, low: under[index] + point.value, high: under[index])
            }
            return TVGraph.Series(
                id: "\(series.category)",
                name: name(series.category),
                color: color(series.category),
                points: series.points.map { TVGraph.Point(date: $0.start, value: abs($0.value)) },
                bands: bands
            )
        }
    }

    private func name(_ category: EnergySourcesTableCategory) -> String {
        let words = strings.energy
        return switch category {
        case .solar: words.solar
        case .batteryOut: words.battery
        case .batteryIn: words.charged(words.battery)
        case .gridConsumption: words.grid
        case .gridReturn: words.returnedToGrid
        case .home: words.home
        case .gas: words.gas
        case .water: words.water
        }
    }
}
#endif
