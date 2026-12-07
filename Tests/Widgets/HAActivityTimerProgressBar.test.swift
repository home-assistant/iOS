import Foundation
@testable import HomeAssistant
import Shared
import Testing

struct HAActivityTimerProgressBarTests {
    @available(iOS 17.2, *)
    @Test func countdownWithTimerStartFillsFromIt() throws {
        let start = Date().addingTimeInterval(-300)
        let end = Date().addingTimeInterval(900)
        let interval = try #require(
            HAActivityTimerProgressBar.interval(start: nil, end: end, direction: .increasing, timerStart: start)
        )
        #expect(interval.range == start ... end)
        #expect(interval.countsDown == false)
    }

    @available(iOS 17.2, *)
    @Test func countdownWithTimerStartStillDrainsByDefault() throws {
        let start = Date().addingTimeInterval(-300)
        let end = Date().addingTimeInterval(900)
        let interval = try #require(
            HAActivityTimerProgressBar.interval(start: nil, end: end, direction: nil, timerStart: start)
        )
        #expect(interval.range == start ... end)
        #expect(interval.countsDown == true)
    }

    @available(iOS 17.2, *)
    @Test func timerStartAtOrAfterTheEndIsIgnored() throws {
        let end = Date().addingTimeInterval(900)
        let before = Date()
        let interval = try #require(
            HAActivityTimerProgressBar.interval(start: nil, end: end, direction: nil, timerStart: end)
        )
        #expect(interval.range.lowerBound >= before)
        #expect(interval.range.upperBound == end)
    }

    @available(iOS 17.2, *)
    @Test func countdownWithoutTimerStartFillsFromNow() throws {
        let end = Date().addingTimeInterval(900)
        let before = Date()
        let interval = try #require(HAActivityTimerProgressBar.interval(start: nil, end: end, direction: nil))
        #expect(interval.range.lowerBound >= before)
    }

    @available(iOS 17.2, *)
    @Test func finishedCountdownHasNoBarEvenWithTimerStart() {
        let end = Date().addingTimeInterval(-60)
        #expect(
            HAActivityTimerProgressBar.interval(
                start: nil,
                end: end,
                direction: nil,
                timerStart: end.addingTimeInterval(-600)
            ) == nil
        )
    }

    @available(iOS 17.2, *)
    @Test func timerStartSurvivesTheContentStateRoundTrip() throws {
        let state = HALiveActivityAttributes.ContentState(
            message: "Workout",
            chronometer: true,
            countdownEnd: Date(timeIntervalSince1970: 1_796_408_400),
            timerStart: Date(timeIntervalSince1970: 1_796_407_200)
        )
        let decoded = try JSONDecoder().decode(
            HALiveActivityAttributes.ContentState.self,
            from: JSONEncoder().encode(state)
        )
        #expect(decoded.timerStart == state.timerStart)
    }

    @available(iOS 17.2, *)
    @Test func compactRingUsesTimerStart() {
        let start = Date().addingTimeInterval(-300)
        let end = Date().addingTimeInterval(900)
        let state = HALiveActivityAttributes.ContentState(
            message: "Workout",
            chronometer: true,
            countdownEnd: end,
            timerStart: start,
            progressBarDirection: "increasing"
        )
        #expect(
            HACompactTrailingLimitedWidthContent(state: state) == .timerRing(range: start ... end, countsDown: false)
        )
    }
}
