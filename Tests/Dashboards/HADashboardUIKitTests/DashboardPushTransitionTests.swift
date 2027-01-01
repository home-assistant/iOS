@testable import HADashboardUIKit
import Testing

/// What the server answers while a pushed screen slides in waits for the screen to arrive.
struct DashboardPushTransitionTests {
    @Test func anAnswerThatComesWhileAScreenSlidesInWaitsForIt() {
        let start = ContinuousClock.now
        #expect(DashboardPushTransition.remaining(since: start, now: start) == .milliseconds(450))
        #expect(DashboardPushTransition.remaining(since: start, now: start + .milliseconds(200)) == .milliseconds(250))
        #expect(DashboardPushTransition.remaining(since: start, now: start + .seconds(2)) == .zero)
    }
}
