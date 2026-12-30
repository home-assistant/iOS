import Foundation
@testable import Shared
import Testing

struct WatchComplicationRefreshOrderTests {
    private let earlier = Date(timeIntervalSince1970: 1000)
    private let later = Date(timeIntervalSince1970: 2000)

    @Test func complicationsThatMissedOutGoFirst() {
        let order = WatchComplicationRefreshOrder.sorted(
            ["live", "failed", "never", "cached"],
            lastAttempts: [
                "live": .init(wasLive: true, date: earlier),
                "failed": .init(wasLive: false, date: later),
                "cached": .init(wasLive: false, date: earlier),
            ]
        )
        #expect(order == ["never", "cached", "failed", "live"])
    }

    @Test func theLongestUnrefreshedGoesFirstAmongLiveOnes() {
        let order = WatchComplicationRefreshOrder.sorted(
            ["recent", "old"],
            lastAttempts: [
                "recent": .init(wasLive: true, date: later),
                "old": .init(wasLive: true, date: earlier),
            ]
        )
        #expect(order == ["old", "recent"])
    }

    @Test func keepsTheConfiguredOrderOnTies() {
        let attempts: [String: WatchComplicationRefreshOrder.LastAttempt] = [
            "b": .init(wasLive: true, date: earlier),
            "a": .init(wasLive: true, date: earlier),
        ]
        #expect(WatchComplicationRefreshOrder.sorted(["c", "d"], lastAttempts: [:]) == ["c", "d"])
        #expect(WatchComplicationRefreshOrder.sorted(["b", "a"], lastAttempts: attempts) == ["b", "a"])
    }

    @Test func aNeverAttemptedComplicationGoesBeforeAnAttemptedOneThatAlsoMissedOut() {
        let order = WatchComplicationRefreshOrder.sorted(
            ["failed", "never"],
            lastAttempts: ["failed": .init(wasLive: false, date: earlier)]
        )
        #expect(order == ["never", "failed"])
    }
}
