#if os(tvOS)
import Foundation
@testable import HADashboardTVKit
import Testing

struct TVGraphRangeTests {
    @Test func theCardsOwnRangeIsAmongThoseOffered() {
        let own = TVGraphRange(hours: 12)
        #expect(TVGraphRange.offered(TVGraphRange.history, own: own).map(\.hours) == [6, 12, 24, 72, 168])
        #expect(TVGraphRange.offered(TVGraphRange.history, own: TVGraphRange(hours: 24)) == TVGraphRange.history)
    }

    @Test(arguments: [(1.0, "1 hour"), (24, "24 hours"), (72, "3 days"), (8760, "1 year")])
    func isCalledWhatItIs(hours: Double, expected: String) {
        #expect(TVGraphRange(hours: hours).title(locale: Locale(identifier: "en_GB")) == expected)
    }

    @Test func isCalledSoInTheUsersLanguage() {
        #expect(TVGraphRange(hours: 72).title(locale: Locale(identifier: "pt_BR")) == "3 dias")
    }

    @Test(arguments: [
        (24.0, HADashboardStatisticsGraphPeriod.hour, HADashboardStatisticsGraphPeriod.hour),
        (168, .hour, .day),
        (720, .day, .day),
        (8760, .day, .month),
    ])
    func longerRangesHaveLongerPeriods(
        hours: Double,
        lines: HADashboardStatisticsGraphPeriod,
        bars: HADashboardStatisticsGraphPeriod
    ) {
        #expect(TVGraphRange(hours: hours).statisticsPeriod(isLine: true) == lines)
        #expect(TVGraphRange(hours: hours).statisticsPeriod(isLine: false) == bars)
    }
}
#endif
