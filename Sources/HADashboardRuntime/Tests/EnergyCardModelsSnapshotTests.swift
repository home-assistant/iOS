import Foundation
@testable import HADashboardRuntime
import SnapshotTesting
import Testing

/// What the energy cards are drawn from, for three hours of a grid, solar panels and a battery
/// (`EnergyFixtures`) with two devices, one inside the other: every model, written out whole.
///
/// The unit tests check the figures the frontend gives for the same numbers; these keep the rest
/// of each model (labels, order, units, what is hidden) from changing unnoticed. They do not
/// depend on the device or OS they were recorded on (an iPhone 17 Pro simulator running iOS
/// 27.2). To record, set `SNAPSHOT_TESTING_RECORD=all` in the test scheme's environment, run the
/// tests once, and run them again without it to confirm them.
struct EnergyCardModelsSnapshotTests {
    private let preferences: EnergyDashboardPreferences = {
        var preferences = EnergyFixtures.gridSolarBattery
        preferences.devices = [
            EnergyDashboardPreferences.Device(statistic: "heat_pump", name: "Heat pump"),
            EnergyDashboardPreferences.Device(statistic: "washer"),
            EnergyDashboardPreferences.Device(statistic: "dryer", includedIn: "washer"),
        ]
        return preferences
    }()

    private let changes: EnergyChanges = {
        var values = EnergyFixtures.gridSolarBatteryChanges.byStatistic
        let devices = EnergyFixtures.changes([
            "heat_pump": [0.8, 0.6, 1.2],
            "washer": [0, 0.9, 0.4],
            "dryer": [0, 0.3, 0.4],
        ])
        values.merge(devices.byStatistic) { first, _ in first }
        return EnergyChanges(byStatistic: values)
    }()

    @Test func theSourcesTable() {
        assertSnapshot(
            of: EnergySourcesTable(preferences: preferences, changes: changes, info: EnergyFixtures.info),
            as: .dump
        )
    }

    @Test func theSummarysTotals() {
        assertSnapshot(
            of: EnergySourcesTable(
                preferences: preferences,
                changes: changes,
                info: EnergyFixtures.info,
                onlyTotals: true
            ),
            as: .dump
        )
    }

    @Test func theUsageGraph() {
        assertSnapshot(
            of: EnergyUsageGraph(preferences: preferences, changes: changes, info: EnergyFixtures.info),
            as: .dump
        )
    }

    @Test func theDistribution() {
        assertSnapshot(of: EnergyDistributionValues(preferences: preferences, changes: changes), as: .dump)
    }

    @Test func theGridBalance() {
        assertSnapshot(of: EnergyGridBalance(preferences: preferences, changes: changes), as: .dump)
    }

    @Test(arguments: EnergyGaugeKind.allCases)
    func eachGauge(_ kind: EnergyGaugeKind) {
        assertSnapshot(
            of: EnergyGauge(kind, preferences: preferences, changes: changes),
            as: .dump,
            named: kind.rawValue
        )
    }

    @Test func theDevices() {
        assertSnapshot(
            of: EnergyDevicesTotals(preferences: preferences, changes: changes, includesUntracked: true),
            as: .dump
        )
        assertSnapshot(of: EnergyDevicesDetail(preferences: preferences, changes: changes), as: .dump, named: "detail")
    }

    @Test func theViewsAndTheirCards() {
        assertSnapshot(of: EnergyDashboardStrategy.views(preferences: preferences), as: .dump)
    }
}
