import Foundation
@testable import HADashboardRuntime
import Testing

/// The figures of the distribution, grid balance and gauge cards.
struct EnergyCardValuesTests {
    private let preferences = EnergyFixtures.gridSolarBattery
    private let changes = EnergyFixtures.gridSolarBatteryChanges

    private func close(_ lhs: Double?, _ rhs: Double, _ accuracy: Double = 1e-9) -> Bool {
        lhs.map { abs($0 - rhs) < accuracy } ?? false
    }

    @Test func theGridBalanceIsImportLessExport() {
        let balance = EnergyGridBalance(preferences: preferences, changes: changes)
        #expect(balance.imported == 3.3)
        #expect(balance.exported == 1.8)
        #expect(close(balance.net, 1.5))
        #expect(balance.isNetImport)
        #expect(balance.importedShare == 1)
        #expect(close(balance.exportedShare, 1.8 / 3.3))
        #expect(close(balance.netShare, 1.5 / 3.3))
        #expect(EnergyGridBalance.usesSignificantDigits(0.004))
        #expect(!EnergyGridBalance.usesSignificantDigits(0.04))
    }

    @Test func theGaugesAreWorkedOutAsTheirCardsDo() {
        let neutrality = EnergyGauge(.gridNeutrality, preferences: preferences, changes: changes)
        #expect(close(neutrality.value, 1 - 1.8 / 3.3))
        #expect(close(neutrality.netEnergy, 1.5))
        #expect(neutrality.text == .netConsumedGrid)

        let solar = EnergyGauge(.solarConsumed, preferences: preferences, changes: changes)
        #expect(close(solar.value, 55))
        #expect(solar.severity == .normal)

        let sufficiency = EnergyGauge(.selfSufficiency, preferences: preferences, changes: changes)
        #expect(close(sufficiency.value, (1 - 3.3 / 5.3) * 100))
        #expect(sufficiency.severity == .yellow)

        // 1.5 kWh of fossil energy out of 3.3 imported and 2.2 of the sun's own: 72.73% low-carbon.
        let carbon = EnergyGauge(
            .carbonConsumed,
            preferences: preferences,
            changes: changes,
            carbonSignal: .available,
            fossilEnergyConsumption: ["a": 1, "b": 0.5]
        )
        #expect(carbon.value == 72.73)
        #expect(carbon.severity == .normal)
        #expect(carbon.text == .lowCarbonConsumed)
    }

    @Test func aGaugeWithoutItsMeterHidesOrSaysWhy() {
        let gridOnly = EnergyDashboardPreferences(sources: [.grid(EnergyGridSource(exportStatistic: "grid.out"))])
        #expect(EnergyGauge(.gridNeutrality, preferences: gridOnly, changes: changes).isHidden)
        #expect(EnergyGauge(.solarConsumed, preferences: gridOnly, changes: changes).isHidden)
        #expect(EnergyGauge(.carbonConsumed, preferences: preferences, changes: changes).isHidden)
        #expect(EnergyGauge(
            .carbonConsumed,
            preferences: preferences,
            changes: changes,
            carbonSignal: .withoutState
        ).text == .entityNotFound)
        #expect(EnergyGauge(
            .carbonConsumed,
            preferences: preferences,
            changes: changes,
            carbonSignal: .available
        ).text == .lowCarbonNotCalculated)

        let solarWithoutExport = EnergyDashboardPreferences(sources: [
            .grid(EnergyGridSource(importStatistic: "grid.in")),
            .solar(EnergySolarSource(statistic: "solar")),
        ])
        let noExport = EnergyGauge(.solarConsumed, preferences: solarWithoutExport, changes: changes)
        #expect(noExport.value == nil)
        #expect(noExport.text == .solarConsumedNotCalculated)
        let noSun = EnergyGauge(
            .solarConsumed,
            preferences: preferences,
            changes: EnergyFixtures.changes(["grid.in": [1]])
        )
        #expect(noSun.text == .notProducedSolar)
        #expect(EnergyGauge(
            .selfSufficiency,
            preferences: preferences,
            changes: EnergyChanges(byStatistic: [:])
        ).text == .selfSufficiencyNotCalculated)
    }

    @Test func theDistributionHasEveryFigureOfItsCard() {
        let values = EnergyDistributionValues(preferences: preferences, changes: changes)
        #expect(values.hasGrid && values.hasReturn && values.hasSolar && values.hasBattery)
        #expect(!values.hasGas && !values.hasWater && values.gasUsage == nil)
        #expect(close(values.fromGrid, 3.3))
        #expect(close(values.returnedToGrid, 1.8))
        #expect(close(values.solarProduction, 4))
        #expect(close(values.batteryIn, 1.5))
        #expect(close(values.batteryOut, 1.3))
        #expect(close(values.solarConsumption, 1.2))
        #expect(close(values.batteryConsumption, 1.3))
        #expect(close(values.gridConsumption, 2.8))
        #expect(close(values.solarToGrid, 1.8))
        #expect(close(values.solarToBattery, 1))
        #expect(close(values.gridToBattery, 0.5))
        #expect(close(values.batteryToGrid, 0))
        #expect(close(values.homeToGrid, 0))
        #expect(close(values.homeConsumption, 5.3))
        #expect(values.sharedUnit == "kWh")
        #expect(values.batteryStateOfCharge == nil)
        #expect(close(values.homeArcs.solar, 1.2 / 5.3))
        #expect(close(values.homeArcs.battery, 1.3 / 5.3))
        #expect(close(values.homeArcs.grid, 2.8 / 5.3))
        #expect(values.homeArcs.lowCarbon == nil)
        #expect(values.homeArcs.isSegmented)
        // The flows that round to 0 Wh have no dot; the rest run faster the bigger they are.
        #expect(values.dots.map(\.flow) == [
            .solarToGrid, .solarToHome, .gridToHome, .solarToBattery, .batteryToHome, .gridToBattery,
        ])
        #expect(close(values.dots[2].duration, 6 - 2.8 / 8.6 * 5))
    }

    @Test func theDistributionSplitsTheGridByCarbon() {
        let values = EnergyDistributionValues(
            preferences: preferences,
            changes: changes,
            carbonSignal: .available,
            fossilEnergyConsumption: ["a": 1.5]
        )
        #expect(close(values.lowCarbonEnergy, 1.8))
        let highCarbon = 1.5 * 2.8 / 3.3
        #expect(close(values.highCarbonConsumption, highCarbon))
        #expect(close(values.homeArcs.grid, highCarbon / 5.3))
        #expect(close(values.homeArcs.lowCarbon, (2.8 - highCarbon) / 5.3))
    }

    @Test func theBatteriesChargeIsWeightedByCapacity() {
        let batteries = EnergyDashboardPreferences(sources: [
            .battery(EnergyBatterySource(chargeStatistic: "a.in", stateOfChargeEntity: "sensor.a", capacity: 10)),
            .battery(EnergyBatterySource(chargeStatistic: "b.in", stateOfChargeEntity: "sensor.b")),
            .battery(EnergyBatterySource(
                chargeStatistic: "c.in",
                stateOfChargeEntity: "sensor.c",
                capacityEntity: "sensor.c_capacity"
            )),
        ])
        let readings: [String: (Double, String?)] = [
            "sensor.a": (80, "%"), "sensor.b": (40, "%"), "sensor.c": (20, "%"), "sensor.c_capacity": (5000, "Wh"),
        ]
        let values = EnergyDistributionValues(
            preferences: batteries,
            changes: changes,
            includesNow: true,
            entityReading: { readings[$0].map { (value: $0.0, unit: $0.1) } }
        )
        // a weighs 10 kWh, c 5 kWh, and b the mean of those, 7.5 kWh.
        #expect(close(values.batteryStateOfCharge, (80 * 10 + 40 * 7.5 + 20 * 5) / 22.5))
        #expect(EnergyDistributionValues(preferences: batteries, changes: changes).batteryStateOfCharge == nil)
    }

    @Test func distributionFiguresShareTheUnitOfTheLargest() {
        let big = EnergyFixtures.changes(["grid.in": [1500]])
        #expect(EnergyDistributionValues(preferences: preferences, changes: big).sharedUnit == "MWh")
        let arcs = EnergyDistributionHomeArcs(
            usedSolar: 0,
            usedBattery: 0,
            usedGrid: 0,
            hasSolar: true,
            hasGrid: true,
            highCarbonConsumption: nil
        )
        #expect(arcs == EnergyDistributionHomeArcs())
        #expect(!arcs.isSegmented)
    }
}
