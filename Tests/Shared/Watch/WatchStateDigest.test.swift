import Foundation
@testable import Shared
import Testing

struct WatchStateDigestTests {
    private func state(_ entityId: String, _ state: String, updated: String = "2026-07-28T10:00:00+00:00") -> String {
        """
        {
            "entity_id": "\(entityId)",
            "state": "\(state)",
            "attributes": {"friendly_name": "A long name that is left out"},
            "last_changed": "\(updated)",
            "last_updated": "\(updated)",
            "context": {"id": "context", "parent_id": null, "user_id": null}
        }
        """
    }

    @Test func asksForManyEntitiesAFewAtATime() {
        let entityIds = (0 ... WatchStateDigest.batchSize).map { "light.lamp_\($0)" }

        let batches = WatchStateDigest.batches(of: entityIds)

        #expect(batches.map(\.count) == [WatchStateDigest.batchSize, 1])
        #expect(batches.flatMap { $0 } == entityIds)
    }

    @Test func asksForAFewEntitiesAtOnce() {
        #expect(WatchStateDigest.batches(of: ["light.kitchen", "light.hall"]) == [["light.kitchen", "light.hall"]])
        #expect(WatchStateDigest.batches(of: []).isEmpty)
    }

    @Test func keepsOnlyTheEntitiesAskedFor() throws {
        let states = Data("[\(state("light.kitchen", "on")), \(state("light.hall", "off")), {}]".utf8)

        let body = try #require(WatchStateDigest.body(fromStates: states, entityIds: ["light.kitchen", "lock.door"]))

        #expect(WatchStateDigest.digests(from: body) == [
            "light.kitchen": WatchStateDigest(state: "on", lastUpdated: "2026-07-28T10:00:00+00:00"),
        ])
    }

    @Test func isFarSmallerThanTheStatesItIsCutFrom() throws {
        let entityIds = (0 ..< 200).map { "sensor.battery_\($0)" }
        let states = Data("[\(entityIds.map { state($0, "50") }.joined(separator: ","))]".utf8)

        let body = try #require(WatchStateDigest.body(fromStates: states, entityIds: Set(entityIds)))

        #expect(WatchStateDigest.digests(from: body)?.count == 200)
        #expect(body.count < states.count / 3)
        #expect(body.count < WatchMessageSizeLimits.interactiveMessage / 2)
    }

    @Test func isWrittenTheSameWayEveryTime() throws {
        let forwards = Data("[\(state("light.a", "on")), \(state("light.b", "off"))]".utf8)
        let backwards = Data("[\(state("light.b", "off")), \(state("light.a", "on"))]".utf8)

        #expect(
            WatchStateDigest.body(fromStates: forwards, entityIds: ["light.a", "light.b"])
                == WatchStateDigest.body(fromStates: backwards, entityIds: ["light.a", "light.b"])
        )
    }

    @Test func whatIsNotAListOfStatesIsNotCutDown() {
        #expect(WatchStateDigest.body(fromStates: Data(#"{"message": "Unauthorized"}"#.utf8), entityIds: []) == nil)
        #expect(WatchStateDigest.body(fromStates: Data("not json".utf8), entityIds: []) == nil)
    }

    @Test func readsNothingFromWhatIsNotADigest() {
        #expect(WatchStateDigest.digests(from: Data("[]".utf8)) == nil)
        #expect(WatchStateDigest.digests(from: Data("not json".utf8)) == nil)
    }

    @Test func leavesOutAnEntryItCannotRead() {
        let body = Data(#"{"light.a": ["on", "2026-07-28T10:00:00+00:00"], "light.b": ["off"]}"#.utf8)

        #expect(WatchStateDigest.digests(from: body)?.keys.sorted() == ["light.a"])
    }
}
