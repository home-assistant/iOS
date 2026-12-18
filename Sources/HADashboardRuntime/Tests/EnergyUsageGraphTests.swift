import Foundation
@testable import HADashboardRuntime
import Testing

/// The series of the usage graph ("Electricity").
struct EnergyUsageGraphTests {
    private func values(_ series: EnergyUsageSeries) -> [Double] {
        series.points.map { ($0.value * 1000).rounded() / 1000 }
    }

    @Test func theSeriesStackInTheFrontendsOrder() {
        let graph = EnergyUsageGraph(
            preferences: EnergyFixtures.gridSolarBattery,
            changes: EnergyFixtures.gridSolarBatteryChanges,
            info: EnergyFixtures.info
        )
        #expect(graph.series.map(\.id) == [
            "bat.in-to_battery",
            "grid.out-to_grid",
            "used_solar-used_solar",
            "bat.out-from_battery",
            "used_battery-used_battery",
            "grid.in-from_grid",
            "used_grid-used_grid",
        ])
        #expect(values(graph.series[0]) == [-0.5, -1, 0])
        #expect(values(graph.series[1]) == [0, -1.5, -0.3])
        #expect(values(graph.series[2]) == [0, 0.5, 0.7])
        #expect(values(graph.series[3]) == [0.2, 0, 1.1])
        // In the first hour 0.5 kWh of the import charged the battery: the bar shows the 0.7 the
        // home used.
        #expect(values(graph.series[5]) == [0.7, 0.1, 2])
        #expect(graph.series[4].points.isEmpty)
        #expect(graph.series[6].points.isEmpty)
        #expect(graph.legend.count == 5)

        #expect(graph.series[0].label == .statistic("bat.in"))
        #expect(graph.series[1].label == .phrased(.namedGridExported, name: .name("Main")))
        #expect(graph.series[2].label == .phrase(.consumedSolar))
        #expect(graph.series[5].label == .phrased(.namedGridConsumed, name: .name("Main")))
        #expect(graph.series[5].colorIndex == 0)
        #expect(graph.series[2].colorIndex == nil)
        #expect(graph.totalConsumption.map { ($0 * 1000).rounded() / 1000 } == 5.3)
        #expect(graph.netCost.map { ($0 * 1000).rounded() / 1000 } == 0.81)
        #expect(graph.compareSeries.isEmpty)
    }

    @Test func combinedSourcesPutTheSumOnTheFirst() {
        let preferences = EnergyDashboardPreferences(sources: [
            .grid(EnergyGridSource(importStatistic: "a")),
            .grid(EnergyGridSource(importStatistic: "b")),
        ])
        let changes = EnergyFixtures.changes(["a": [1, 2], "b": [0.5, nil]])
        let apart = EnergyUsageGraph(preferences: preferences, changes: changes)
        #expect(apart.series.map(\.id) == ["a-from_grid", "b-from_grid"])
        #expect(values(apart.series[1]) == [0.5, 0])
        #expect(apart.series.map(\.label) == [.statistic("a"), .statistic("b")])
        #expect(apart.series.map(\.colorIndex) == [0, 1])

        let combined = EnergyUsageGraph(preferences: preferences, changes: changes, combine: true)
        #expect(values(combined.series[0]) == [1.5, 2])
        #expect(combined.series[1].points.isEmpty)
        #expect(combined.series[0].label == .phrase(.grid))
        #expect(combined.legend.map(\.id) == ["a-from_grid"])
    }

    @Test func aHomeMeterAddsWhatTheSourcesDoNotExplain() {
        let preferences = EnergyDashboardPreferences(sources: [
            .grid(EnergyGridSource(importStatistic: "grid.in")),
            .home(EnergyHomeSource(statistic: "home", name: "House")),
        ])
        let graph = EnergyUsageGraph(
            preferences: preferences,
            changes: EnergyFixtures.changes(["grid.in": [1, 2], "home": [1.5, 2]]),
            compareChanges: EnergyFixtures.changes(["grid.in": [1], "home": [1]])
        )
        #expect(graph.series.map(\.kind) == [.fromGrid, .usedHome])
        #expect(values(graph.series[1]) == [0.5, 0])
        #expect(graph.series[1].label == .name("House"))
        #expect(graph.compareSeries.map(\.kind) == [.fromGrid, .usedHome])
        #expect(values(graph.compareSeries[1]) == [0])
    }

    @Test func batteriesByDirectionDrawWhatReachedTheHome() {
        let graph = EnergyUsageGraph(preferences: EnergyFixtures.directions, changes: EnergyFixtures.directionsChanges)
        let discharge = graph.series.first { $0.id == "b1.to_home-from_battery" }
        let charge = graph.series.first { $0.id == "b1.from_grid-to_battery" }
        #expect(discharge.map(values) == [0.3, 0.4])
        #expect(charge.map(values) == [-0.8, -1])
        #expect(graph.series.contains { $0.kind == .usedHome })
    }

    @Test func theKindsAreTheFrontendsKeys() {
        #expect(EnergyUsageSeriesKind.allCases.map(\.rawValue) == [
            "to_battery", "to_grid", "used_solar", "from_battery", "used_battery", "from_grid", "used_grid",
            "used_home",
        ])
        #expect(EnergyUsageSeriesKind.allCases.map(\.stackOrder) == [1, 2, 3, 4, 4, 5, 5, 6])
    }
}
