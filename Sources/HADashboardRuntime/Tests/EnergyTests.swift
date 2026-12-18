import Foundation
@testable import HADashboardRuntime
import Testing

/// What the energy dashboard reads and works out.
struct EnergyTests {
    private let preferences = EnergyDashboardPreferences(value: [
        "energy_sources": [
            ["type": "grid", "stat_energy_from": "grid.in", "stat_energy_to": "grid.out", "number_energy_price": 0.3],
            ["type": "solar", "stat_energy_from": "solar"],
            ["type": "battery", "stat_energy_from": "battery.out", "stat_energy_to": "battery.in"],
            ["type": "gas", "stat_energy_from": "gas"],
            ["type": "water", "stat_energy_from": "water"],
        ],
        "device_consumption": [["stat_consumption": "washer", "name": "Washer"], ["stat_consumption": "fridge"]],
    ])

    @Test func theKindsAreTheServers() {
        #expect(EnergySourceKind.allCases.map(\.rawValue) == [
            "grid", "solar", "battery", "gas", "water", "home", "unknown",
        ])
        #expect(EnergyPeriod.allCases.map(\.rawValue) == ["day", "week", "month", "year"])
    }

    @Test func thePreferencesAreReadByWhatEachMeterIs() {
        #expect(preferences.gridImport == ["grid.in"])
        #expect(preferences.gridExport == ["grid.out"])
        #expect(preferences.solar == ["solar"])
        #expect(preferences.batteryIn == ["battery.in"])
        #expect(preferences.batteryOut == ["battery.out"])
        #expect(preferences.gas == ["gas"])
        #expect(preferences.water == ["water"])
        #expect(preferences.gridPrice == 0.3)
        #expect(preferences.devices == [
            EnergyDashboardPreferences.Device(statistic: "washer", name: "Washer"),
            EnergyDashboardPreferences.Device(statistic: "fridge"),
        ])
        #expect(preferences.allStatistics.count == 9)
        #expect(!preferences.isEmpty)
        #expect(preferences.hasElectricity)
        #expect(EnergyDashboardPreferences(value: [:]).isEmpty)
    }

    @Test func anOlderServersGridIsReadToo() {
        let older = EnergyDashboardPreferences(value: ["energy_sources": [[
            "type": "grid",
            "flow_from": [["stat_energy_from": "a", "number_energy_price": 0.2], ["stat_energy_from": "b"]],
            "flow_to": [["stat_energy_to": "c"]],
        ]]])
        #expect(older.gridImport == ["a", "b"])
        #expect(older.gridExport == ["c"])
        #expect(older.gridPrice == 0.2)
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        calendar.firstWeekday = 2
        return calendar
    }

    private func date(_ text: String) -> Date {
        ISO8601DateFormatter().date(from: text) ?? Date()
    }

    @Test func aPeriodIsTheStretchThatHoldsTheMoment() {
        let now = date("2026-12-17T15:30:00Z")
        #expect(
            EnergyPeriod.day.interval(containing: now, calendar: calendar)
                == DateInterval(start: date("2026-12-17T00:00:00Z"), end: date("2026-12-18T00:00:00Z"))
        )
        #expect(EnergyPeriod.week.interval(containing: now, calendar: calendar).start == date("2026-12-14T00:00:00Z"))
        #expect(EnergyPeriod.month.interval(containing: now, calendar: calendar).start == date("2026-12-01T00:00:00Z"))
        #expect(EnergyPeriod.year.interval(containing: now, calendar: calendar).start == date("2026-01-01T00:00:00Z"))
        // The one before and the one after.
        #expect(
            EnergyPeriod.month.interval(containing: now, movedBy: -1, calendar: calendar).start
                == date("2026-11-01T00:00:00Z")
        )
        #expect(
            EnergyPeriod.day.interval(containing: now, movedBy: 1, calendar: calendar).start
                == date("2026-12-18T00:00:00Z")
        )
        #expect(EnergyPeriod.allCases.map(\.statisticsPeriod) == ["hour", "day", "day", "month"])
    }

    private func changes() -> EnergyChanges {
        let first = 1_800_000_000_000.0
        let second = first + 3_600_000
        let rows: (Double, Double) -> HADashboardValue = { one, two in
            [["start": .number(first), "change": .number(one)], ["start": .number(second), "change": .number(two)]]
        }
        return EnergyChanges(value: [
            "grid.in": rows(1, 0.5),
            "grid.out": rows(0, 0.5),
            "solar": rows(0, 2),
            "battery.in": rows(0, 0.5),
            "battery.out": rows(0.25, 0),
            "gas": rows(0.1, 0.2),
            "water": rows(10, 5),
        ])
    }

    @Test func theTotalsAreWhatEachMeterGrewBy() {
        let summary = EnergySummary(preferences: preferences, changes: changes())
        #expect(summary.gridImport == 1.5)
        #expect(summary.gridExport == 0.5)
        #expect(summary.solar == 2)
        #expect(summary.batteryIn == 0.5)
        #expect(summary.batteryOut == 0.25)
        #expect(abs(summary.gas - 0.3) < 0.0001)
        #expect(summary.water == 15)
        // The sun's 2, less 0.5 to the grid and 0.5 to the batteries.
        #expect(summary.solarConsumed == 1)
        // 1.5 + 2 + 0.25 from the grid, the sun and the batteries, less 0.5 and 0.5 sent on.
        #expect(summary.homeConsumption == 2.75)
    }

    @Test func theUsageIsByWhereItCameFromInEachPart() {
        let usage = EnergySummary.usage(preferences: preferences, changes: changes())
        #expect(usage.count == 2)
        #expect(usage[0] == EnergyUsage(
            start: Date(timeIntervalSince1970: 1_800_000_000),
            fromGrid: 1,
            fromSolar: 0,
            fromBattery: 0.25
        ))
        #expect(usage[1].fromGrid == 0.5)
        #expect(usage[1].fromSolar == 1)
        #expect(usage[1].fromBattery == 0)
    }

    @Test func aStatisticWithNoChangesCountsForNothing() {
        let changes = EnergyChanges(value: ["grid.in": []])
        #expect(changes.total(["grid.in", "unknown"]) == 0)
        #expect(changes.starts.isEmpty)
    }
}
