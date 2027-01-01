#if os(iOS)
import Foundation
@testable import HADashboardUIKit
import Testing

/// The rows and days an activity list is made of.
@MainActor
struct LogbookDaysTests {
    private let context = DashboardSnapshotFixtures.context
    private let now = DashboardSnapshotFixtures.now

    @Test func entriesAreUnderTheDayTheyHappenedOn() {
        let days = context.logbookDays(of: DashboardSnapshotFixtures.logbook, now: now)
        #expect(days.map(\.entries.count) == [3, 1])
        // An entry keeps its place among the ones given, whichever day it is under.
        #expect(days.flatMap(\.entries).map(\.id) == ["0", "1", "2", "3"])
        #expect(days.flatMap(\.entries).map(\.isUnavailable) == [false, false, false, true])
    }

    @Test func anEntryThatCannotBeReadIsLeftOutWithoutMovingTheOthers() {
        let events = [HADashboardValue.object([:])] + DashboardSnapshotFixtures.logbook.prefix(1)
        #expect(context.logbookDays(of: events, now: now).flatMap(\.entries).map(\.id) == ["1"])
    }

    @Test func whatCausedAnEntryHasItsIcon() throws {
        let entries = context.logbookDays(of: DashboardSnapshotFixtures.logbook, now: now).flatMap(\.entries)
        #expect(entries[0].cause == nil)
        let cause = try #require(entries[2].cause)
        #expect(cause.name == "Morning coffee")
        #expect(cause.badge != nil)
    }

    @Test func onlyTodayAndYesterdayAreCalledByName() {
        let titles = (0 ... 2).map { context.logbookDayTitle(now.addingTimeInterval(-86400 * Double($0)), now: now) }
        let dates = (0 ... 2).map { context.presenter.dateText(now.addingTimeInterval(-86400 * Double($0))) }
        #expect(titles[0] == "Today\(DashboardEntityPresenter.separator)\(dates[0])")
        #expect(titles[1] == "Yesterday\(DashboardEntityPresenter.separator)\(dates[1])")
        #expect(titles[2] == dates[2])
    }
}
#endif
