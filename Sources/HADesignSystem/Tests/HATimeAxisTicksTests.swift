import Foundation
@testable import HADesignSystem
import Testing

/// Where a chart's time axis puts its marks.
struct HATimeAxisTicksTests {
    private static let utc = TimeZone(identifier: "UTC") ?? .gmt
    /// 2026-12-16 16:25 UTC.
    private static let start = Date(timeIntervalSince1970: 1_797_438_300)

    private func hours(_ dates: [Date]) -> [Double] {
        dates.map { ($0.timeIntervalSince1970.truncatingRemainder(dividingBy: 86400)) / 3600 }
    }

    @Test func sixHoursAreMarkedEveryHour() {
        let marks = HATimeAxisTicks.dates(
            from: Self.start,
            to: Self.start.addingTimeInterval(6 * 3600),
            timeZone: Self.utc
        )
        #expect(hours(marks) == [17, 18, 19, 20, 21, 22])
    }

    @Test func aDayIsMarkedEveryFourHours() {
        let marks = HATimeAxisTicks.dates(
            from: Self.start,
            to: Self.start.addingTimeInterval(24 * 3600),
            timeZone: Self.utc
        )
        #expect(hours(marks) == [20, 0, 4, 8, 12, 16])
    }

    @Test func marksFallOnWholeHoursWhereTheReaderLives() throws {
        let kolkata = try #require(TimeZone(identifier: "Asia/Kolkata"))
        let marks = HATimeAxisTicks.dates(
            from: Self.start,
            to: Self.start.addingTimeInterval(6 * 3600),
            timeZone: kolkata
        )
        // Half past the hour in UTC is the hour in India.
        #expect(hours(marks).allSatisfy { $0.truncatingRemainder(dividingBy: 1) == 0.5 })
    }

    private static let roughIntervals: [(rough: Double, expected: Double)] = [
        (40, 30), (240, 120), (720, 600), (3000, 3600), (4320, 3600), (17280, 14400), (46800, 43200),
        (259_200, 172_800),
    ]

    @Test(arguments: roughIntervals)
    func aRoughIntervalIsRoundedToARoundOne(rough: Double, expected: Double) {
        #expect(HATimeAxisTicks.interval(forApproximate: rough) == expected)
    }

    @Test func noSpanNoMarks() {
        #expect(HATimeAxisTicks.dates(from: Self.start, to: Self.start, timeZone: Self.utc).isEmpty)
    }
}
