import Foundation
@testable import HADashboardRuntime
import Testing

/// Summing the meters and splitting them into flows, as the frontend's `getSummedData` and
/// `computeConsumptionData` do.
struct EnergyFlowTests {
    private func close(_ lhs: Double?, _ rhs: Double, _ accuracy: Double = 1e-9) -> Bool {
        lhs.map { abs($0 - rhs) < accuracy } ?? false
    }

    @Test func theMetersAreSummedByWhatTheyMeasure() {
        let sum = EnergySumData(
            preferences: EnergyFixtures.gridSolarBattery,
            changes: EnergyFixtures.gridSolarBatteryChanges
        )
        #expect(sum.timestamps == [EnergyFixtures.start(0), EnergyFixtures.start(1), EnergyFixtures.start(2)])
        #expect(close(sum.total(.fromGrid), 3.3))
        #expect(close(sum.total(.toGrid), 1.8))
        #expect(close(sum.total(.solar), 4))
        #expect(close(sum.total(.toBattery), 1.5))
        #expect(close(sum.total(.fromBattery), 1.3))
        // No home meter and no battery by direction: those series are not there at all.
        #expect(sum.total(.home) == nil)
        #expect(sum.series[.batteryToHome] == nil)
        #expect(!sum.hasMeasuredBatteryFlows)
    }

    @Test func theFlowsFollowTheFrontendsPriorities() {
        let sum = EnergySumData(
            preferences: EnergyFixtures.gridSolarBattery,
            changes: EnergyFixtures.gridSolarBatteryChanges
        )
        let consumption = EnergyConsumption(sum)
        let total = consumption.total
        #expect(close(total.usedTotal, 5.3))
        #expect(close(total.gridToBattery, 0.5))
        #expect(close(total.batteryToGrid, 0))
        #expect(close(total.solarToBattery, 1))
        #expect(close(total.solarToGrid, 1.8))
        #expect(close(total.usedSolar, 1.2))
        #expect(close(total.usedGrid, 2.8))
        #expect(close(total.usedBattery, 1.3))
        // In the first hour the 0.5 kWh charge beyond what the home used came from the grid.
        let first = consumption[EnergyFixtures.start(0)]
        #expect(close(first.usedTotal, 0.9))
        #expect(close(first.gridToBattery, 0.5))
        #expect(close(first.usedGrid, 0.7))
        #expect(close(first.usedBattery, 0.2))
    }

    @Test func measuredBatteryDirectionsAreKeptAndAHomeMeterIsTheHomesUse() {
        let sum = EnergySumData(preferences: EnergyFixtures.directions, changes: EnergyFixtures.directionsChanges)
        #expect(sum.hasMeasuredBatteryFlows)
        #expect(close(sum.total(.toBatteryTotals), 0.6))
        #expect(close(sum.total(.fromBatteryTotals), 0.4))
        #expect(close(sum.total(.toBattery), 2.4))
        #expect(close(sum.total(.fromBattery), 1.3))
        let total = EnergyConsumption(sum).total
        #expect(close(total.usedTotal, 4.1))
        #expect(close(total.gridToBattery, 0.8))
        #expect(close(total.batteryToGrid, 0.2))
        #expect(close(total.solarToBattery, 1.6))
        #expect(close(total.solarToGrid, 1))
        #expect(close(total.usedSolar, 1.9))
        #expect(close(total.usedGrid, 1.7))
        #expect(close(total.usedBattery, 1.1))
    }

    @Test func aSinglePartIsSplitInOrder() {
        let inferred = EnergyFlows.split(EnergyFlowInput(
            fromGrid: 3,
            toGrid: 1,
            solar: 2,
            toBattery: 2.5,
            fromBattery: 0.5
        ))
        #expect(inferred == EnergyFlows(
            usedTotal: 2,
            usedSolar: 0,
            usedBattery: 0,
            usedGrid: 2,
            gridToBattery: 1,
            solarToBattery: 1.5,
            solarToGrid: 0.5,
            batteryToGrid: 0.5
        ))
        let measured = EnergyFlows.split(
            EnergyFlowInput(fromGrid: 1, toGrid: 0.5, solar: 2),
            measured: EnergyMeasuredBatteryFlows(
                gridToBattery: 0.3,
                solarToBattery: 0.5,
                batteryToHome: 0.6,
                batteryToGrid: 0.1
            )
        )
        #expect(close(measured.usedTotal, 2.4))
        #expect(close(measured.usedSolar, 1.1))
        #expect(close(measured.usedGrid, 0.7))
        #expect(close(measured.usedBattery, 0.6))
        #expect(close(measured.gridToBattery, 0.3))
        #expect(close(measured.batteryToGrid, 0.1))
        #expect(close(measured.solarToBattery, 0.5))
        #expect(close(measured.solarToGrid, 0.4))
    }

    @Test func solarConsumedFollowsTheSunThroughTheBattery() {
        let sum = EnergySumData(
            preferences: EnergyFixtures.gridSolarBattery,
            changes: EnergyFixtures.gridSolarBatteryChanges
        )
        #expect(close(EnergyGauge.solarConsumedShare(sum, hasBattery: true), 55))
        // Without the battery only what the home used of the sun directly counts: 1.2 of 4.
        #expect(close(EnergyGauge.solarConsumedShare(sum, hasBattery: false), 30))
        let directions = EnergySumData(
            preferences: EnergyFixtures.directions,
            changes: EnergyFixtures.directionsChanges
        )
        #expect(close(EnergyGauge.solarConsumedShare(directions, hasBattery: true), 200.0 / 3))
        #expect(EnergyGauge.solarConsumedShare(EnergySumData(
            preferences: EnergyFixtures.gridSolarBattery,
            changes: EnergyFixtures.changes(["solar": [0]])
        ), hasBattery: true) == nil)
    }

    @Test func consumptionIsScaledToTheUnitItReadsBestIn() {
        #expect(EnergyQuantity.consumption(0.5, unit: "kWh") == EnergyQuantity(
            value: 500,
            unit: "Wh",
            maximumFractionDigits: 0
        ))
        #expect(EnergyQuantity.consumption(1234.5, unit: "kWh") == EnergyQuantity(
            value: 1.2345,
            unit: "MWh",
            maximumFractionDigits: 2
        ))
        #expect(EnergyQuantity.consumption(42, unit: "kWh").maximumFractionDigits == 1)
        #expect(EnergyQuantity.consumption(0, unit: "kWh").unit == "Wh")
        #expect(EnergyQuantity.consumption(2_500_000, unit: "kWh", targetUnit: "MWh").value == 2500)
        // Units outside the ladder stay, and a display precision holds where the unit did.
        #expect(EnergyQuantity.consumption(3.14159, unit: "m³", displayPrecision: 3) == EnergyQuantity(
            value: 3.14159,
            unit: "m³",
            minimumFractionDigits: 3,
            maximumFractionDigits: 3
        ))
        #expect(EnergyQuantity.power(watts: 850) == EnergyQuantity(value: 850, unit: "W", maximumFractionDigits: 0))
        #expect(EnergyQuantity.power(watts: 1234) == EnergyQuantity(
            value: 1.234,
            unit: "kW",
            maximumFractionDigits: 3
        ))
    }

    @Test func ambiguousPartsMoveToTheCombinedSeries() {
        var bySource: [String: [Date: Double]] = [
            "a": [EnergyFixtures.start(1): 1, EnergyFixtures.start(2): 2],
            "b": [EnergyFixtures.start(1): 0.005, EnergyFixtures.start(2): 1],
        ]
        let combined = EnergyUsageGraph.combinedUsed(
            &bySource,
            notUsed: [EnergyFixtures.start(1): 0.5, EnergyFixtures.start(2): 0.5],
            used: [EnergyFixtures.start(1): 0.6, EnergyFixtures.start(2): 2]
        )
        // "b" is under 1% of the first part, so "a" alone shows what the home used there.
        #expect(bySource == ["a": [EnergyFixtures.start(1): 0.6], "b": [:]])
        #expect(combined == [EnergyFixtures.start(2): 2])
    }

    @Test func theGridsNetCostIsImportCostLessCompensation() {
        let changes = EnergyFixtures.gridSolarBatteryChanges
        #expect(close(
            changes.gridNetCost(EnergyFixtures.gridSolarBattery.gridSources, info: EnergyFixtures.info),
            0.81
        ))
        #expect(changes.gridNetCost([EnergyGridSource(importStatistic: "grid.in")], info: EnergyInfo()) == nil)
        #expect(changes.growth("unknown") == nil)
        #expect(changes.growth(["unknown", "solar"]) == 4)
    }
}
