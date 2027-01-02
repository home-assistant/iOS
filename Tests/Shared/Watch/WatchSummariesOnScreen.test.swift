import Foundation
@testable import Shared
import Testing

struct WatchSummariesOnScreenTests {
    private func card(_ summary: String) -> HADashboardHomeSummaryCard {
        HADashboardHomeSummaryCard(value: ["summary": .string(summary)])
    }

    @Test func noSummaryIsOnScreenAtFirst() {
        #expect(WatchSummariesOnScreen().cards.isEmpty)
    }

    @Test func aSummaryIsOnScreenFromWhenItStartsUntilItStops() {
        var summaries = WatchSummariesOnScreen()

        summaries.start(card("light"))
        summaries.start(card("climate"))
        #expect(summaries.cards == [card("light"), card("climate")])

        summaries.stop(card("light"))
        #expect(summaries.cards == [card("climate")])

        summaries.stop(card("climate"))
        #expect(summaries.cards.isEmpty)
    }

    @Test func aSummaryTwoViewsDrawStaysUntilBothStopped() {
        var summaries = WatchSummariesOnScreen()
        summaries.start(card("light"))
        summaries.start(card("light"))

        summaries.stop(card("light"))
        #expect(summaries.cards == [card("light")])

        summaries.stop(card("light"))
        #expect(summaries.cards.isEmpty)
    }

    @Test func stoppingASummaryThatNeverStartedChangesNothing() {
        var summaries = WatchSummariesOnScreen()
        summaries.start(card("light"))

        summaries.stop(card("security"))

        #expect(summaries.cards == [card("light")])
    }
}
