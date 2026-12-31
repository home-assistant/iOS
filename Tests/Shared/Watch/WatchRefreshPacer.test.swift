import Foundation
@testable import Shared
import Testing

struct WatchRefreshPacerTests {
    private let start = Date(timeIntervalSince1970: 1_785_232_800)

    private func makePacer() -> WatchRefreshPacer {
        WatchRefreshPacer(interval: 60, retryInterval: 15, abandonInterval: 30)
    }

    private func after(_ seconds: TimeInterval) -> Date {
        start.addingTimeInterval(seconds)
    }

    @Test func theFirstRefreshIsDueAtOnce() {
        var pacer = makePacer()

        #expect(pacer.isDue(at: start))
        #expect(pacer.begin(at: start) == 1)
    }

    @Test func asksForOneAnswerAtATime() {
        var pacer = makePacer()
        _ = pacer.begin(at: start)

        #expect(pacer.isInFlight(at: after(20)))
        #expect(pacer.begin(at: after(20)) == nil)
        #expect(pacer.begin(at: after(20), isForced: true) == nil)
    }

    @Test func anAnswerThatTookLongIsStillTaken() throws {
        var pacer = makePacer()
        let request = try #require(pacer.begin(at: start))

        #expect(pacer.finish(request, succeeded: true, at: after(25)))
        #expect(pacer.lastSuccess == after(25))
        #expect(pacer.hasFailed == false)
    }

    @Test func isDueAgainAnIntervalAfterItStarted() throws {
        var pacer = makePacer()
        let request = try #require(pacer.begin(at: start))
        _ = pacer.finish(request, succeeded: true, at: after(2))

        #expect(pacer.isDue(at: after(30)) == false)
        #expect(pacer.isDue(at: after(60)))
    }

    @Test func aTimerThatFiresALittleEarlyStillRefreshes() throws {
        var pacer = WatchRefreshPacer(interval: 5, retryInterval: 5, abandonInterval: 15)
        let request = try #require(pacer.begin(at: start))
        _ = pacer.finish(request, succeeded: true, at: after(1))

        #expect(pacer.isDue(at: after(4)) == false)
        #expect(pacer.isDue(at: after(5 - WatchRefreshPacer.tolerance)))
    }

    @Test func retriesSoonerAfterAFailure() throws {
        var pacer = makePacer()
        let request = try #require(pacer.begin(at: start))

        #expect(pacer.finish(request, succeeded: false, at: after(2)) == false)
        #expect(pacer.hasFailed)
        #expect(pacer.lastSuccess == nil)
        #expect(pacer.isDue(at: after(10)) == false)
        #expect(pacer.isDue(at: after(15)))
    }

    @Test func aForcedRefreshDoesNotWaitForTheInterval() throws {
        var pacer = makePacer()
        let request = try #require(pacer.begin(at: start))
        _ = pacer.finish(request, succeeded: true, at: after(1))

        #expect(pacer.begin(at: after(2)) == nil)
        #expect(pacer.begin(at: after(2), isForced: true) == 2)
    }

    @Test func givesUpWaitingForAnAnswerThatNeverComes() throws {
        var pacer = makePacer()
        _ = pacer.begin(at: start)

        #expect(pacer.isInFlight(at: after(30)) == false)
        #expect(pacer.begin(at: after(30), isForced: true) == 2)
    }

    @Test func anOlderAnswerDoesNotReplaceANewerOne() throws {
        var pacer = makePacer()
        let abandoned = try #require(pacer.begin(at: start))
        let later = try #require(pacer.begin(at: after(60)))

        #expect(pacer.finish(later, succeeded: true, at: after(61)))
        #expect(pacer.finish(abandoned, succeeded: true, at: after(62)) == false)
        #expect(pacer.lastSuccess == after(61))
    }

    @Test func anAbandonedAnswerIsTakenWhileNothingNewerCame() throws {
        var pacer = makePacer()
        let abandoned = try #require(pacer.begin(at: start))
        let later = try #require(pacer.begin(at: after(60)))

        #expect(pacer.finish(abandoned, succeeded: true, at: after(61)))
        #expect(pacer.isInFlight(at: after(61)))
        #expect(pacer.finish(later, succeeded: true, at: after(62)))
        #expect(pacer.isInFlight(at: after(62)) == false)
    }

    @Test func anOlderFailureDoesNotCountAgainstANewerRequest() throws {
        var pacer = makePacer()
        let abandoned = try #require(pacer.begin(at: start))
        _ = try #require(pacer.begin(at: after(60)))

        #expect(pacer.finish(abandoned, succeeded: false, at: after(61)) == false)
        #expect(pacer.hasFailed == false)
    }

    @Test func aSuccessClearsAFailure() throws {
        var pacer = makePacer()
        let failed = try #require(pacer.begin(at: start))
        _ = pacer.finish(failed, succeeded: false, at: after(1))
        let retried = try #require(pacer.begin(at: after(15)))

        #expect(pacer.finish(retried, succeeded: true, at: after(16)))
        #expect(pacer.hasFailed == false)
    }
}
