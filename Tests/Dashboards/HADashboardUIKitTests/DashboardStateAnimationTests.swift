@testable import HADashboardUIKit
import Testing

/// When a change of states is animated.
struct DashboardStateAnimationTests {
    @Test func theFirstStatesAreDrawnAsTheyAre() {
        #expect(DashboardStateAnimation.animation(isFirstStates: true, reducesMotion: false) == nil)
        #expect(DashboardStateAnimation.animation(isFirstStates: true, reducesMotion: true) == nil)
    }

    @Test func aChangeIsAnimatedAndLessSoWhenTheUserAsksForLessMotion() {
        let full = DashboardStateAnimation.animation(isFirstStates: false, reducesMotion: false)
        let reduced = DashboardStateAnimation.animation(isFirstStates: false, reducesMotion: true)
        #expect(full != nil)
        #expect(reduced != nil)
        #expect(full != reduced)
    }
}
