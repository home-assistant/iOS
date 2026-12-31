import Foundation
import HAKit
@testable import Shared
import Testing

struct HAEntityWatchStateDigestTests {
    private let known = Date(timeIntervalSince1970: 1_785_232_800)

    private func makeEntity(state: String = "off") throws -> HAEntity {
        try HAEntity(
            entityId: "light.kitchen",
            state: state,
            lastChanged: known,
            lastUpdated: known,
            attributes: ["friendly_name": "Kitchen"],
            context: .init(id: "", userId: nil, parentId: nil)
        )
    }

    private func digest(_ state: String, secondsLater: TimeInterval) -> WatchStateDigest {
        let lastUpdated = ISO8601DateFormatter().string(from: known.addingTimeInterval(secondsLater))
        return WatchStateDigest(state: state, lastUpdated: lastUpdated)
    }

    @Test func takesANewerState() throws {
        let entity = try makeEntity()
        let updated = try #require(entity.applying(digest("on", secondsLater: 5)))

        #expect(updated.state == "on")
        #expect(updated.lastUpdated == known.addingTimeInterval(5))
        #expect(updated.lastChanged == known.addingTimeInterval(5))
        #expect(updated.attributes["friendly_name"] as? String == "Kitchen")
    }

    @Test func theSameStateHeardOfLaterKeepsWhenItChanged() throws {
        let entity = try makeEntity()
        let updated = try #require(entity.applying(digest("off", secondsLater: 5)))

        #expect(updated.state == "off")
        #expect(updated.lastUpdated == known.addingTimeInterval(5))
        #expect(updated.lastChanged == known)
    }

    @Test func anOlderAnswerThatComesLateIsNotNewerThanTheSameStateHeardOfSince() throws {
        let entity = try makeEntity()
        let confirmed = try #require(entity.applying(digest("off", secondsLater: 10)))
        let late = try #require(entity.applying(digest("on", secondsLater: 5)))

        #expect(confirmed.lastUpdated > late.lastUpdated)
        #expect(confirmed.applying(digest("on", secondsLater: 5)) == nil)
    }

    @Test func leavesAloneWhatIsNoNewer() throws {
        let entity = try makeEntity()
        #expect(entity.applying(digest("off", secondsLater: 0)) == nil)
    }

    @Test func leavesOutAStateOlderThanWhatIsKnown() throws {
        let entity = try makeEntity()
        #expect(entity.applying(digest("on", secondsLater: -5)) == nil)
        #expect(entity.applying(digest("on", secondsLater: 0)) == nil)
    }

    @Test func leavesOutAStateWithNoTellingWhenItIsFrom() throws {
        let entity = try makeEntity()
        #expect(entity.applying(WatchStateDigest(state: "on", lastUpdated: "yesterday")) == nil)
    }
}
