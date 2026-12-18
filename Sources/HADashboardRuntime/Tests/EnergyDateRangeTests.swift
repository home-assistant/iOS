import Foundation
@testable import HADashboardRuntime
import Testing

/// The stretches the energy dashboard shows: statistics periods, compared stretches, the period
/// selector's shapes, and moving between stretches.
struct EnergyDateRangeTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        calendar.firstWeekday = 2
        return calendar
    }()

    private let now = Date(timeIntervalSince1970: 1_797_604_200) // 2026-12-18T14:30:00Z

    private func date(_ text: String) -> Date {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: text) ?? ISO8601DateFormatter().date(from: text) ?? Date()
    }

    /// From the start of the first day to the end of the last.
    private func days(_ first: String, _ last: String) -> EnergyDateRange {
        EnergyDateRange(start: date("\(first)T00:00:00Z"), end: date("\(last)T23:59:59.999Z"))
    }

    @Test func thePresetsAreWholeDays() {
        #expect(now == date("2026-12-18T14:30:00Z"))
        #expect(EnergyRangePreset.today.range(now: now, calendar: calendar) == days("2026-12-18", "2026-12-18"))
        #expect(EnergyRangePreset.yesterday.range(now: now, calendar: calendar) == days("2026-12-17", "2026-12-17"))
        #expect(EnergyRangePreset.thisWeek.range(now: now, calendar: calendar) == days("2026-12-14", "2026-12-20"))
        #expect(EnergyRangePreset.thisMonth.range(now: now, calendar: calendar) == days("2026-12-01", "2026-12-31"))
        #expect(EnergyRangePreset.thisQuarter.range(now: now, calendar: calendar) == days("2026-10-01", "2026-12-31"))
        #expect(EnergyRangePreset.thisYear.range(now: now, calendar: calendar) == days("2026-01-01", "2026-12-31"))
        #expect(EnergyRangePreset.last7Days.range(now: now, calendar: calendar) == days("2026-12-11", "2026-12-18"))
        #expect(EnergyRangePreset.last12Months.range(now: now, calendar: calendar) == days("2026-01-01", "2026-12-31"))
        #expect(EnergyRangePreset.allCases.map(\.rawValue) == [
            "today", "yesterday", "this_week", "this_month", "this_quarter", "this_year", "now-7d", "now-30d",
            "now-365d", "now-12m",
        ])
    }

    @Test func beforeOneOClockTodayOpensOnYesterday() {
        let early = date("2026-12-18T00:30:00Z")
        #expect(
            EnergyRangePreset.today.initialRange(now: early, calendar: calendar, midnightRollover: false)
                == days("2026-12-17", "2026-12-17")
        )
        #expect(
            EnergyRangePreset.today.initialRange(now: early, calendar: calendar, midnightRollover: true)
                == days("2026-12-18", "2026-12-18")
        )
        #expect(
            EnergyRangePreset.today.initialRange(now: now, calendar: calendar, midnightRollover: false)
                == days("2026-12-18", "2026-12-18")
        )
    }

    @Test func thePeriodOfTheStatisticsFollowsTheLength() {
        let period = { (range: EnergyDateRange, fine: Bool) in range.suggestedPeriod(fine: fine, calendar: calendar) }
        #expect(period(days("2026-12-18", "2026-12-18"), false) == .hour)
        #expect(period(days("2026-12-14", "2026-12-20"), false) == .day)
        #expect(period(days("2026-12-01", "2026-12-31"), false) == .day)
        #expect(period(days("2026-10-01", "2026-12-31"), false) == .month)
        #expect(period(days("2026-01-01", "2026-12-31"), false) == .month)
        #expect(period(days("2026-12-18", "2026-12-18"), true) == .fiveMinutes)
        #expect(period(days("2026-12-01", "2026-12-31"), true) == .hour)
        #expect(period(days("2026-01-01", "2026-12-31"), true) == .day)
        #expect(EnergyStatisticsPeriod.allCases.map(\.rawValue) == ["5minute", "hour", "day", "month"])
    }

    @Test func theComparedStretchIsTheOneBeforeOrAYearEarlier() {
        let today = days("2026-12-18", "2026-12-18")
        #expect(today.compareRange(.previous, calendar: calendar) == EnergyDateRange(
            start: date("2026-12-17T00:00:00Z"),
            end: date("2026-12-17T23:59:59.999Z")
        ))
        #expect(
            days("2026-12-01", "2026-12-31").compareRange(.previous, calendar: calendar).start
                == date("2026-11-01T00:00:00Z")
        )
        #expect(
            days("2026-10-01", "2026-12-31").compareRange(.previous, calendar: calendar).start
                == date("2026-07-01T00:00:00Z")
        )
        #expect(
            days("2026-12-12", "2026-12-18").compareRange(.previous, calendar: calendar).start
                == date("2026-12-05T00:00:00Z")
        )
        #expect(today.compareRange(.yearOverYear, calendar: calendar) == days("2025-12-18", "2025-12-18"))
        #expect(EnergyCompareMode.allCases.map(\.rawValue) == ["previous", "yoy"])
    }

    @Test func theSelectorNamesTheShapeOfTheStretch() {
        let kind = { (range: EnergyDateRange) in range.kind(calendar: calendar) }
        #expect(kind(days("2026-12-18", "2026-12-18")) == .day)
        #expect(kind(days("2026-12-01", "2026-12-31")) == .month)
        #expect(kind(days("2026-10-01", "2026-12-31")) == .quarter)
        #expect(kind(days("2026-11-01", "2027-01-31")) == .months)
        #expect(kind(days("2026-01-01", "2026-12-31")) == .year)
        #expect(kind(days("2025-02-01", "2026-01-31")) == .twelveMonths)
        #expect(kind(days("2026-03-01", "2026-06-30")) == .months)
        #expect(kind(days("2026-12-14", "2026-12-20")) == .other)
        #expect(EnergyRangeKind.allCases.map(\.rawValue) == [
            "day", "month", "quarter", "year", "12month", "months", "other",
        ])
    }

    @Test func theSubtitleShowsYearsThatAreNotThisOne() {
        #expect(days("2026-12-01", "2026-12-31").subtitleYears(now: now, calendar: calendar) == nil)
        #expect(
            days("2025-12-01", "2025-12-31").subtitleYears(now: now, calendar: calendar)
                .map { [$0.start, $0.end ?? 0] } == [2025, 0]
        )
        #expect(
            days("2025-12-28", "2026-01-03").subtitleYears(now: now, calendar: calendar)
                .map { [$0.start, $0.end ?? 0] } == [2025, 2026]
        )
        #expect(days("2025-01-01", "2025-12-31").subtitleYears(now: now, calendar: calendar) == nil)
    }

    @Test func previousAndNextMoveByTheShape() {
        #expect(
            days("2026-12-18", "2026-12-18").shifted(forward: true, calendar: calendar)
                == days("2026-12-19", "2026-12-19")
        )
        #expect(
            days("2026-12-01", "2026-12-31").shifted(forward: false, calendar: calendar)
                == days("2026-11-01", "2026-11-30")
        )
        #expect(
            days("2026-10-01", "2026-12-31").shifted(forward: true, calendar: calendar)
                == days("2027-01-01", "2027-03-31")
        )
        #expect(
            days("2026-12-14", "2026-12-20").shifted(forward: false, calendar: calendar)
                == days("2026-12-07", "2026-12-13")
        )
        let hours = EnergyDateRange(start: date("2026-12-18T10:00:00Z"), end: date("2026-12-18T12:00:00Z"))
        #expect(
            hours.shifted(forward: true, calendar: calendar)
                == EnergyDateRange(start: date("2026-12-18T12:00:00Z"), end: date("2026-12-18T14:00:00Z"))
        )
    }

    @Test func nowIsTheSameShapeHoldingToday() {
        #expect(
            days("2025-03-01", "2025-03-31").containingNow(now, calendar: calendar)
                == days("2026-12-01", "2026-12-31")
        )
        #expect(
            days("2025-03-01", "2025-06-30").containingNow(now, calendar: calendar)
                == days("2026-09-01", "2026-12-31")
        )
        #expect(
            days("2025-06-02", "2025-06-08").containingNow(now, calendar: calendar)
                == days("2026-12-14", "2026-12-20")
        )
        #expect(
            days("2025-06-01", "2025-06-03").containingNow(now, calendar: calendar)
                == days("2026-12-16", "2026-12-18")
        )
        #expect(
            days("2025-06-01", "2025-06-01").containingNow(now, calendar: calendar)
                == days("2026-12-18", "2026-12-18")
        )
    }
}
