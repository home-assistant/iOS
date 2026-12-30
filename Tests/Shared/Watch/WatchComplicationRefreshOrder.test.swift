import Foundation
@testable import Shared
import Testing

struct WatchComplicationRefreshOrderTests {
    private let earlier = Date(timeIntervalSince1970: 1000)
    private let later = Date(timeIntervalSince1970: 2000)

    @Test func complicationsThatNeverGotAValueGoFirst() {
        let order = WatchComplicationRefreshOrder.sorted(
            ["live", "never", "alsoNever"],
            lastLive: ["live": earlier]
        )
        #expect(order == ["never", "alsoNever", "live"])
    }

    @Test func theLongestWithoutAValueGoesFirst() {
        let order = WatchComplicationRefreshOrder.sorted(
            ["recent", "old"],
            lastLive: ["recent": later, "old": earlier]
        )
        #expect(order == ["old", "recent"])
    }

    @Test func keepsTheConfiguredOrderOnTies() {
        #expect(WatchComplicationRefreshOrder.sorted(["c", "d"], lastLive: [:]) == ["c", "d"])
        #expect(WatchComplicationRefreshOrder.sorted(["b", "a"], lastLive: ["b": earlier, "a": earlier]) == ["b", "a"])
    }

    @Test func everyComplicationGetsAValueWhenEachPassHasRoomForOnlySomeOfThem() {
        let ids = ["a", "b", "c", "d", "e"]
        var lastLive: [String: Date] = [:]
        var refreshedPerPass: [[String]] = []
        for pass in 0 ..< 9 {
            let refreshed = Array(WatchComplicationRefreshOrder.sorted(ids, lastLive: lastLive).prefix(2))
            for id in refreshed {
                lastLive[id] = Date(timeIntervalSince1970: TimeInterval(pass))
            }
            refreshedPerPass.append(refreshed)
        }

        #expect(Set(refreshedPerPass.prefix(3).joined()) == Set(ids))
        for id in ids {
            let passes = refreshedPerPass.indices.filter { refreshedPerPass[$0].contains(id) }
            let gaps = zip(passes, passes.dropFirst()).map { $1 - $0 }
            #expect(gaps.allSatisfy { $0 <= 3 }, "\(id) waited too long: refreshed in passes \(passes)")
        }
    }
}
