import Foundation
@testable import HADashboardRuntime
import Testing

/// The rows of the "Totals" card.
struct EnergySourcesTableTests {
    private let preferences = EnergyDashboardPreferences(sources: [
        .grid(EnergyGridSource(
            importStatistic: "grid.in",
            exportStatistic: "grid.out",
            costStatistic: "grid.cost",
            name: "Main"
        )),
        .grid(EnergyGridSource(importStatistic: "grid2.in")),
        .solar(EnergySolarSource(statistic: "solar")),
        .battery(EnergyBatterySource(chargeStatistic: "bat.in", dischargeStatistic: "bat.out")),
        .gas(EnergyResourceSource(statistic: "gas", costStatistic: "gas.cost")),
        .water(EnergyResourceSource(statistic: "water")),
        .home(EnergyHomeSource(statistic: "home")),
    ])

    private let changes = EnergyFixtures.changes([
        "grid.in": [1, 2],
        "grid.cost": [0.3, 0.6],
        "grid.out": [0.5, 0.5],
        "grid.out.comp": [0.05, 0.05],
        "grid2.in": [1],
        "solar": [2, 2],
        "bat.out": [0.5],
        "bat.in": [1],
        "gas": [3],
        "gas.cost": [1.5],
        "water": [100],
        "home": [5],
    ])

    private struct Row: Equatable {
        let label: EnergyLabel
        let energy: Double?
        let cost: Double?
        let colorIndex: Int?
        let isTotal: Bool
    }

    private func rows(_ table: EnergySourcesTable) -> [Row] {
        table.rows.map {
            Row(
                label: $0.label,
                energy: $0.energy.map { ($0 * 1000).rounded() / 1000 },
                cost: $0.cost.map { ($0 * 1000).rounded() / 1000 },
                colorIndex: $0.colorIndex,
                isTotal: $0.isTotal
            )
        }
    }

    @Test func everySourceHasARowAndEveryKindATotalInTheFrontendsOrder() {
        let table = EnergySourcesTable(preferences: preferences, changes: changes, info: EnergyFixtures.info)
        #expect(table.showsCosts)
        #expect(!table.showsCompare)
        #expect(rows(table) == [
            Row(label: .locationName, energy: 5, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .statistic("solar"), energy: 4, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.solarTotal), energy: 4, cost: nil, colorIndex: nil, isTotal: true),
            Row(label: .statistic("bat.out"), energy: 0.5, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .statistic("bat.in"), energy: -1, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.batteryTotal), energy: -0.5, cost: nil, colorIndex: nil, isTotal: true),
            Row(
                label: .phrased(.namedGridImported, name: .name("Main")),
                energy: 3,
                cost: 0.9,
                colorIndex: 0,
                isTotal: false
            ),
            Row(
                label: .phrased(.namedGridExported, name: .name("Main")),
                energy: -1,
                cost: -0.1,
                colorIndex: 0,
                isTotal: false
            ),
            Row(label: .statistic("grid2.in"), energy: 1, cost: 0, colorIndex: 1, isTotal: false),
            Row(label: .phrase(.gridTotal), energy: 3, cost: 0.8, colorIndex: nil, isTotal: true),
            Row(label: .statistic("gas"), energy: 3, cost: 1.5, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.gasTotal), energy: 3, cost: 1.5, colorIndex: nil, isTotal: true),
            Row(label: .statistic("water"), energy: 100, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.waterTotal), energy: 100, cost: nil, colorIndex: nil, isTotal: true),
            Row(label: .phrase(.totalCosts), energy: nil, cost: 2.3, colorIndex: nil, isTotal: true),
        ])
        #expect(table.rows[0].moreInfoEntity == "home")
        #expect(table.rows[2].moreInfoEntity == nil)
        #expect(table.rows[10].unit == "m³")
        #expect(table.rows[12].unit == "L")
    }

    @Test func theSummaryShowsOnlyTotalsWithBullets() {
        let table = EnergySourcesTable(
            preferences: preferences,
            changes: changes,
            info: EnergyFixtures.info,
            onlyTotals: true,
            combine: true
        )
        #expect(rows(table) == [
            Row(label: .locationName, energy: 5, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.solarTotal), energy: 4, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.batteryTotal), energy: -0.5, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.gridTotal), energy: 3, cost: 0.8, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.gasTotal), energy: 3, cost: 1.5, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.waterTotal), energy: 100, cost: nil, colorIndex: 0, isTotal: false),
            Row(label: .phrase(.totalCosts), energy: nil, cost: 2.3, colorIndex: nil, isTotal: true),
        ])
    }

    @Test func combinedSourcesShareARow() {
        let table = EnergySourcesTable(
            preferences: preferences,
            changes: changes,
            info: EnergyFixtures.info,
            types: [.grid],
            combine: true
        )
        #expect(rows(table) == [
            Row(
                label: .phrased(.namedGridImported, name: .phrase(.grid)),
                energy: 4,
                cost: 0.9,
                colorIndex: 0,
                isTotal: false
            ),
            Row(
                label: .phrased(.namedGridExported, name: .phrase(.grid)),
                energy: -1,
                cost: -0.1,
                colorIndex: 0,
                isTotal: false
            ),
            Row(label: .phrase(.gridTotal), energy: 3, cost: 0.8, colorIndex: nil, isTotal: true),
        ])
    }

    @Test func theComparedStretchIsASecondLine() {
        let table = EnergySourcesTable(
            preferences: preferences,
            changes: changes,
            compareChanges: EnergyFixtures.changes(["solar": [1], "water": [50]]),
            types: [.solar, .water]
        )
        #expect(table.showsCompare)
        #expect(!table.showsCosts)
        #expect(table.rows.map(\.compareEnergy) == [1, 1, 50, 50])
    }

    @Test func aSourceWithoutDataIsLeftOut() {
        let table = EnergySourcesTable(
            preferences: preferences,
            changes: EnergyFixtures.changes(["water": [1]]),
            types: [.solar, .water]
        )
        #expect(table.rows.map(\.label) == [
            .phrase(.solarTotal), .statistic("water"), .phrase(.waterTotal),
        ])
    }

    @Test func namedBatteriesAndBatteriesByDirectionAreNamed() {
        let batteries = EnergyDashboardPreferences(sources: [
            .battery(EnergyBatterySource(chargeStatistic: "a.in", dischargeStatistic: "a.out", name: "Garage")),
            .battery(EnergyBatterySource(flows: EnergyBatteryFlowStatistics(
                gridToBattery: "b.from_grid",
                solarToBattery: "b.from_solar",
                batteryToHome: "b.to_home"
            ))),
        ])
        let table = EnergySourcesTable(
            preferences: batteries,
            changes: EnergyFixtures.changes([
                "a.in": [1], "a.out": [2], "b.from_grid": [1], "b.from_solar": [2], "b.to_home": [2.5],
            ])
        )
        #expect(table.rows.map(\.label) == [
            .phrased(.namedBatteryDischarged, name: .name("Garage")),
            .phrased(.namedBatteryCharged, name: .name("Garage")),
            .phrased(.namedBatteryDischarged, name: .device("b.to_home")),
            .phrased(.namedBatteryCharged, name: .device("b.to_home")),
            .phrase(.batteryTotal),
        ])
        // Two charge directions are summed, so the row opens no single entity.
        #expect(table.rows[3].energy == -3)
        #expect(table.rows[3].moreInfoEntity == nil)
        #expect(table.rows[2].moreInfoEntity == "b.to_home")
        #expect(table.rows[2].colorIndex == 1)
    }
}
