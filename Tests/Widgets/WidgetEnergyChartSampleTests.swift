@testable import HomeAssistant

import Foundation
import Testing

/// The sample day the gallery and the previews draw: its series have to add up the way a real
/// home's do, or the chart shows a stack no home could produce.
struct WidgetEnergyChartSampleTests {
    private static let dayStart = Date(timeIntervalSince1970: 1_700_000_000)

    @available(iOS 17, *)
    @Test func theSampleDayIsTwentyFourHourlyBucketsWithoutABattery() {
        let points = WidgetEnergyChartSample.day(startingAt: Self.dayStart)
        #expect(points.map(\.date) == (0 ..< 24).map { Self.dayStart.addingTimeInterval(Double($0) * 3600) })
        #expect(points.allSatisfy { $0.batteryCharged == 0 && $0.batteryDischarged == 0 })
        // Generation only between six in the morning and six in the evening.
        #expect(points[3].solar == 0)
        #expect(points[12].solar > 1.5)
        // A bucket either draws from the grid or returns to it, never both.
        #expect(points.allSatisfy { $0.grid == 0 || $0.gridReturned == 0 })
    }

    /// The battery stores part of the midday surplus and gives it back over the evening, taking
    /// that energy off the export and the grid draw respectively.
    @available(iOS 17, *)
    @Test func theBatteryDayShiftsTheSurplusIntoTheEvening() {
        let plain = WidgetEnergyChartSample.day(startingAt: Self.dayStart)
        let battery = WidgetEnergyChartSample.dayWithBattery(startingAt: Self.dayStart)
        #expect(battery.count == 24)
        for hour in 0 ..< 24 {
            let point = battery[hour]
            #expect(point.solar == plain[hour].solar)
            #expect(abs(point.gridReturned + point.batteryCharged - plain[hour].gridReturned) < 0.000_001)
            #expect(abs(point.grid + point.batteryDischarged - plain[hour].grid) < 0.000_001)
            if !(10 ... 15).contains(hour) {
                #expect(point.batteryCharged == 0)
            }
            if !(18 ... 22).contains(hour) {
                #expect(point.batteryDischarged == 0)
            }
        }
        #expect(battery[12].batteryCharged == 0.9)
        #expect(battery[20].batteryDischarged == 0.7)

        let totals = WidgetEnergyChartSample.totals(of: battery)
        #expect(abs(totals.batteryCharged - battery.reduce(0) { $0 + $1.batteryCharged }) < 0.000_001)
        #expect(totals.batteryDischarged > 0)
        #expect(abs(totals.gridConsumed - battery.reduce(0) { $0 + $1.grid }) < 0.000_001)
        #expect(abs(totals.gridReturned - battery.reduce(0) { $0 + $1.gridReturned }) < 0.000_001)
        #expect(abs(totals.solarGenerated - plain.reduce(0) { $0 + $1.solar }) < 0.000_001)
    }
}
