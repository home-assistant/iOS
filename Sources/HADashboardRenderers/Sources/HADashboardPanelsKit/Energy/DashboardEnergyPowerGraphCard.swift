import HADashboardUIKit
import SwiftUI

/// The `power-sources-graph` card: the power of the sun, the batteries and the grid over the period, piled
/// up, and a line of what the home used. The legend says what each is now.
struct DashboardEnergyPowerGraphCard: View {
    /// How often the statistics are read again: the recorder adds to them every five minutes.
    private static let refreshInterval: Duration = .seconds(300)
    private static let usageID = "usage"

    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var states: DashboardStateStore
    /// The means of the live meters in kW, by statistic, once they were read.
    @State private var statistics: [String: [DashboardStatisticsPoint]]?
    @State private var hidden: Set<String> = []

    let title: String
    let preferences: EnergyDashboardPreferences
    let range: EnergyDateRange
    let showsLegend: Bool
    /// What it says where there is nothing to draw.
    let noDataText: String

    var body: some View {
        let profile = profile
        HAEnergyGraphCard(title: title, noDataText: statistics != nil && profile.isEmpty ? noDataText : nil) {
            EmptyView()
        } content: {
            if statistics == nil {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 200)
            } else {
                chart(profile)
            }
        }
        .task(id: DashboardStatisticsRequest.power(of: preferences, over: range)) {
            await follow()
        }
    }

    // MARK: - Drawing

    private var profile: EnergyPowerProfile {
        let now = Date()
        return EnergyPowerProfile(
            preferences: preferences,
            statistics: statistics ?? [:],
            now: range.start <= now && now <= range.end ? (now, { watts($0).map { $0 / 1000 } }) : nil
        )
    }

    private func chart(_ profile: EnergyPowerProfile) -> some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            HAStackedAreaChart(
                series: profile.series.compactMap { series in
                    let kind = Kind(series.category)
                    return hidden.contains(kind.rawValue) ? nil : HAStackedAreaSeries(
                        id: "\(series.category)",
                        name: name(of: kind),
                        color: kind.color,
                        points: series.points.map { .init(date: $0.start, value: $0.value) }
                    )
                },
                line: hidden.contains(Self.usageID) || profile.isEmpty ? nil : HAStackedAreaSeries(
                    id: Self.usageID,
                    name: strings.energyGraphConsumption,
                    color: DashboardEnergyColors.usage,
                    points: profile.usage.map { .init(date: $0.start, value: $0.value) }
                ),
                height: 200,
                timeZone: context.presenter.timeZone,
                domain: range.start ... max(range.end, range.start),
                axisLabel: { context.presenter.axisText($0, spanning: range.end.timeIntervalSince(range.start)) },
                valueUnit: "kW"
            )
            if showsLegend, !profile.isEmpty {
                HAEnergyChartLegend(items: legend, hidden: $hidden)
            }
        }
    }

    /// The kinds of source there are, in the frontend's order, then what the home used.
    private var legend: [HAEnergyChartLegendItem] {
        let figures = DashboardEnergyFigures(presenter: context.presenter)
        return Kind.allCases.compactMap { kind in
            let meters = kind.meters(preferences)
            guard !meters.isEmpty else {
                return nil
            }
            let readings = meters.compactMap(watts)
            return HAEnergyChartLegendItem(
                id: kind.rawValue,
                name: name(of: kind),
                color: kind.color,
                value: readings.isEmpty ? nil : figures.power(watts: readings.reduce(0, +)),
                isLabelTappable: false
            )
        } + [HAEnergyChartLegendItem(
            id: Self.usageID,
            name: strings.energyGraphConsumption,
            color: DashboardEnergyColors.usage,
            value: figures.power(watts: EnergyLiveReading.homePower(preferences, entity: states.entity)),
            isLabelTappable: false
        )]
    }

    private func watts(_ meter: String) -> Double? {
        EnergyLiveReading.watts(states.entity(meter))
    }

    private func name(of kind: Kind) -> String {
        switch kind {
        case .solar: strings.energySolar
        case .grid: strings.energyGrid
        case .battery: strings.energyBattery
        }
    }

    // MARK: - Reading

    /// Reads the statistics, and again as they grow, for as long as the card is there.
    private func follow() async {
        statistics = nil
        while !Task.isCancelled {
            if let request = DashboardStatisticsRequest.power(of: preferences, over: range) {
                let read = await context.loadStatisticsDuringPeriod(request)
                guard !Task.isCancelled else {
                    return
                }
                // What was read before stays where it can't be read again.
                statistics = read ?? statistics ?? [:]
            } else {
                statistics = [:]
            }
            try? await Task.sleep(for: Self.refreshInterval)
        }
    }
}

private extension DashboardEnergyPowerGraphCard {
    /// What the graph tells apart. What came from the grid or a battery and what went back to it are one,
    /// over nothing and under it, as in the frontend.
    enum Kind: String, CaseIterable {
        case solar
        case grid
        case battery

        init(_ category: EnergySourcesTableCategory) {
            self = switch category {
            case .batteryIn, .batteryOut: .battery
            case .gridConsumption, .gridReturn: .grid
            case .home, .solar, .gas, .water: .solar
            }
        }

        var color: Color {
            switch self {
            case .solar: DashboardEnergyColors.color(.solar)
            case .grid: DashboardEnergyColors.color(.gridConsumption)
            case .battery: DashboardEnergyColors.color(.batteryOut)
            }
        }

        func meters(_ preferences: EnergyDashboardPreferences) -> [String] {
            switch self {
            case .solar: preferences.solarSources.compactMap(\.rateStatistic)
            case .grid: preferences.gridSources.compactMap(\.rateStatistic)
            case .battery: preferences.batterySources.compactMap(\.rateStatistic)
            }
        }
    }
}

#Preview {
    let context = DashboardPanelsPreviewFixtures.context
    DashboardEnergyPowerGraphCard(
        states: context.states,
        title: "Power profile",
        preferences: DashboardPanelsPreviewFixtures.energyPreferences,
        range: EnergyDateRange(
            start: DashboardPanelsPreviewFixtures.morning.start,
            end: DashboardPanelsPreviewFixtures.morning.end
        ),
        showsLegend: true,
        noDataText: "There is no data for this period."
    )
    .padding()
    .environmentObject(context)
}
