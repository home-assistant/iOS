import Foundation
@testable import HADashboardRuntime
import Testing

/// A sensor's long-term statistics, as the recorder sends them and as the details draw them.
struct DashboardStatisticsPointTests {
    @Test func aStretchIsReadWithItsTimesInMilliseconds() {
        let point = DashboardStatisticsPoint([
            "start": 1_628_630_100_000, "end": 1_628_630_400_000, "mean": 21.5, "min": 21, "max": 22.25,
        ])
        #expect(point == DashboardStatisticsPoint(
            start: Date(timeIntervalSince1970: 1_628_630_100),
            end: Date(timeIntervalSince1970: 1_628_630_400),
            mean: 21.5,
            min: 21,
            max: 22.25
        ))
        #expect(point?.value == 21.5)
        // Without its times there is nowhere to draw it.
        #expect(DashboardStatisticsPoint(["mean": 21.5]) == nil)
    }

    @Test func whatIsCountedIsDrawnByItsReading() {
        let point = DashboardStatisticsPoint(["start": 0, "end": 300_000, "state": 1234.5, "mean": .null])
        #expect(point?.value == 1234.5)
        #expect(DashboardStatisticsPoint(["start": 0, "end": 300_000])?.value == nil)
    }

    @Test func onlyASensorThatSaysHowItsReadingsAddUpHasStatistics() {
        let measurement: [String: Any] = ["state_class": "measurement"]
        #expect(DashboardStatisticsPoint.areKept(for: "sensor.a", attributes: measurement, components: ["recorder"]))
        #expect(!DashboardStatisticsPoint.areKept(for: "sensor.a", attributes: [:], components: ["recorder"]))
        #expect(!DashboardStatisticsPoint.areKept(for: "sensor.a", attributes: measurement, components: ["history"]))
        #expect(!DashboardStatisticsPoint.areKept(for: "number.a", attributes: measurement, components: ["recorder"]))
    }
}
