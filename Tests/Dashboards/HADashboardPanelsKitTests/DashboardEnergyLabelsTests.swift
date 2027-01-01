@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the energy cards call their sources, devices and totals.
@MainActor
struct DashboardEnergyLabelsTests {
    private let labels = DashboardEnergyLabels(
        context: DashboardPreviewFixtures.context,
        metadata: [
            "sensor.grid_import": (name: "Grid import", unit: "kWh"),
            "light.ceiling": (name: "Recorder name", unit: nil),
        ],
        strings: DashboardPanelStrings()
    )

    @Test func aStatisticIsItsEntitysNameThenItsRecordedNameThenItsId() {
        #expect(labels.text(.statistic("light.ceiling")) == "Ceiling light")
        #expect(labels.text(.statistic("sensor.grid_import")) == "Grid import")
        #expect(labels.text(.statistic("sensor.unknown")) == "sensor.unknown")
    }

    @Test func aDeviceMeterIsItsDevicesNameThenItsStatisticsLabel() {
        #expect(labels.text(.device("sensor.remote_battery")) == "Remote")
        #expect(labels.text(.device("light.ceiling")) == "Ceiling light")
        #expect(labels.text(.device("sensor.grid_import")) == "Grid import")
        #expect(labels.text(.device("sensor.unknown")) == "sensor.unknown")
    }

    @Test func aNameIsShownAsItIsAndTheHomeIsCalledHome() {
        #expect(labels.text(.name("Heat pump")) == "Heat pump")
        #expect(labels.text(.locationName) == "Home")
    }

    @Test func aPhraseIsPutAroundTheLabelItNames() {
        #expect(labels.text(.phrase(.solarTotal)) == "Solar total")
        #expect(
            labels
                .text(.phrased(.namedGridImported, name: .statistic("sensor.grid_import"))) == "Grid import imported"
        )
        #expect(labels.text(.suffixed(.name("Heat pump"), .untracked)) == "Heat pump (untracked)")
        #expect(labels.text(.phrased(.namedBatteryCharged, name: .device("sensor.remote_battery"))) == "Remote charged")
    }
}
