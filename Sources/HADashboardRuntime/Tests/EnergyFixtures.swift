import Foundation
@testable import HADashboardRuntime

/// Statistics and preferences the energy tests share. The expected figures in the tests were
/// worked out by running the frontend's own functions (tag 20261125.6) on the same numbers.
enum EnergyFixtures {
    /// The start of the hourly part `index`, from 1_800_000_000 s.
    static func start(_ index: Int) -> Date {
        Date(timeIntervalSince1970: 1_800_000_000 + Double(index) * 3600)
    }

    /// Hourly changes by statistic; a `nil` is a part without a change.
    static func changes(_ values: [String: [Double?]]) -> EnergyChanges {
        EnergyChanges(byStatistic: values.mapValues { changes in
            changes.enumerated().compactMap { index, value in
                value.map { EnergyChanges.Change(start: start(index), value: $0) }
            }
        })
    }

    /// A grid that imports and exports, solar panels and a battery set up with totals.
    static let gridSolarBattery = EnergyDashboardPreferences(sources: [
        .grid(EnergyGridSource(
            importStatistic: "grid.in",
            exportStatistic: "grid.out",
            costStatistic: "grid.cost",
            name: "Main"
        )),
        .solar(EnergySolarSource(statistic: "solar")),
        .battery(EnergyBatterySource(chargeStatistic: "bat.in", dischargeStatistic: "bat.out")),
    ])

    static let gridSolarBatteryChanges = changes([
        "grid.in": [1.2, 0.1, 2.0],
        "grid.out": [0, 1.5, 0.3],
        "grid.cost": [0.36, 0.03, 0.6],
        "grid.out.comp": [0, 0.15, 0.03],
        "solar": [0, 3.0, 1.0],
        "bat.in": [0.5, 1.0, 0],
        "bat.out": [0.2, 0, 1.1],
    ])

    /// The server keeps the export's compensation as a statistic of its own.
    static let info = EnergyInfo(costSensors: ["grid.out": "grid.out.comp"])

    /// A battery set up by direction beside one set up with totals, and a home meter.
    static let directions = EnergyDashboardPreferences(sources: [
        .grid(EnergyGridSource(importStatistic: "grid.in", exportStatistic: "grid.out")),
        .solar(EnergySolarSource(statistic: "solar")),
        .battery(EnergyBatterySource(flows: EnergyBatteryFlowStatistics(
            gridToBattery: "b1.from_grid",
            solarToBattery: "b1.from_solar",
            batteryToHome: "b1.to_home",
            batteryToGrid: "b1.to_grid"
        ))),
        .battery(EnergyBatterySource(chargeStatistic: "b2.in", dischargeStatistic: "b2.out")),
        .home(EnergyHomeSource(statistic: "home")),
    ])

    static let directionsChanges = changes([
        "grid.in": [2.0, 0.5],
        "grid.out": [0.2, 1.0],
        "solar": [0.5, 4.0],
        "b1.from_grid": [0.8, 0],
        "b1.from_solar": [0, 1.0],
        "b1.to_home": [0.3, 0.4],
        "b1.to_grid": [0, 0.2],
        "b2.in": [0.1, 0.5],
        "b2.out": [0.4, 0],
        "home": [1.9, 2.2],
    ])
}
