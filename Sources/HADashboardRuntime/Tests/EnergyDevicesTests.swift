import Foundation
@testable import HADashboardRuntime
import Testing

/// The individual devices charts: the hierarchy through `included_in_stat`, the order, and what
/// the devices leave of the home's use.
struct EnergyDevicesTests {
    private let preferences = EnergyDashboardPreferences(
        sources: [.grid(EnergyGridSource(importStatistic: "grid.in"))],
        devices: [
            .init(statistic: "washer", name: "Washer"),
            .init(statistic: "heat_pump"),
            .init(statistic: "compressor", includedIn: "heat_pump"),
            .init(statistic: "fridge"),
        ]
    )

    private let changes = EnergyFixtures.changes([
        "grid.in": [4, 4],
        "heat_pump": [2, 3],
        "compressor": [0.5, 4],
        "washer": [1, 0],
        "fridge": [0.3, 0.3],
    ])

    private func close(_ lhs: Double?, _ rhs: Double) -> Bool {
        lhs.map { abs($0 - rhs) < 1e-9 } ?? false
    }

    @Test func theDetailChartSubtractsChildrenAndOrdersByWhatIsLeft() {
        let detail = EnergyDevicesDetail(preferences: preferences, changes: changes)
        #expect(detail.devices.map(\.statistic) == ["compressor", "washer", "fridge", "heat_pump"])
        #expect(detail.devices.map(\.paletteIndex) == [2, 0, 3, 1])
        #expect(detail.devices.map(\.label) == [
            .device("compressor"), .name("Washer"), .device("fridge"), .suffixed(.device("heat_pump"), .untracked),
        ])
        // The heat pump less its compressor, never below 0; the washer's 0 is not a bar.
        #expect(detail.devices[3].points.map(\.value) == [1.5, 0])
        #expect(detail.devices[1].points == [EnergyChartPoint(start: EnergyFixtures.start(0), value: 1)])
        #expect(close(detail.devices[0].total, 4.5))

        let untracked = detail.untracked
        #expect(untracked?.label == .phrase(.untrackedConsumption))
        #expect(untracked?.points.count == 2)
        #expect(close(untracked?.points[0].value, 0.7))
        #expect(untracked?.points[1].value == 0)
        // In the second hour the devices report 4.3 kWh of the 4 the home used.
        #expect(detail.overReported?.points.count == 1)
        #expect(close(detail.overReported?.points[0].value, -0.3))
        #expect(detail.compareDevices.isEmpty)

        let limited = EnergyDevicesDetail(preferences: preferences, changes: changes, maxDevices: 2)
        #expect(limited.devices.map(\.statistic) == ["compressor", "washer"])
    }

    @Test func withoutAMeterOfTheHomeThereIsNoUntrackedSeries() {
        let devicesOnly = EnergyDashboardPreferences(sources: [], devices: preferences.devices)
        let detail = EnergyDevicesDetail(preferences: devicesOnly, changes: changes, compareChanges: changes)
        #expect(detail.untracked == nil)
        #expect(detail.overReported == nil)
        #expect(detail.compareDevices.count == 4)
    }

    @Test func theDevicesChartTotalsEachDeviceLessItsChildren() {
        let totals = EnergyDevicesTotals(preferences: preferences, changes: changes)
        #expect(totals.entries.map(\.statistic) == ["compressor", "washer", "fridge", "heat_pump"])
        #expect(totals.entries.map { ($0.value * 1000).rounded() / 1000 } == [4.5, 1, 0.6, 0.5])

        let pie = EnergyDevicesTotals(preferences: preferences, changes: changes, includesUntracked: true)
        #expect(pie.entries.map(\.statistic) == ["compressor", nil, "washer", "fridge", "heat_pump"])
        #expect(close(pie.entries[1].value, 8 - 6.6))
        #expect(close(pie.total(), 8))
        #expect(close(pie.total(hiding: ["compressor"]), 3.5))

        let flat = EnergyDevicesTotals(preferences: preferences, changes: changes, hidesCompoundStatistics: true)
        #expect(flat.entries.map(\.statistic) == ["compressor", "washer", "fridge"])

        let compared = EnergyDevicesTotals(
            preferences: preferences,
            changes: changes,
            compareChanges: changes,
            maxDevices: 1
        )
        #expect(compared.entries.count == 1)
        #expect(compared.entries[0].compareValue == 4.5)
    }

    @Test func floorsAndAreasAreDroppedWhenAChildSitsElsewhere() {
        let areas = ["heat_pump": "garden", "compressor": "garden", "fridge": "kitchen"]
        #expect(EnergyDashboardStrategy.showsFloorsAndAreas(
            preferences.devices,
            statistic: .consumption,
            areaOfEntity: { areas[$0] }
        ))
        #expect(!EnergyDashboardStrategy.showsFloorsAndAreas(
            preferences.devices,
            statistic: .consumption,
            areaOfEntity: { $0 == "compressor" ? "kitchen" : areas[$0] }
        ))
        // The Now view looks at the rates, which these devices have none of.
        #expect(EnergyDashboardStrategy.showsFloorsAndAreas(
            preferences.devices,
            statistic: .rate,
            areaOfEntity: { $0 == "compressor" ? "kitchen" : areas[$0] }
        ))
    }
}
