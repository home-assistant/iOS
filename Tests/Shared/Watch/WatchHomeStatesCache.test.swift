import Foundation
@testable import Shared
import SharedTesting
import Testing

@Suite(.isolatedEnvironment)
struct WatchHomeStatesCacheTests {
    private let states = Data("""
    [{
        "entity_id": "light.kitchen",
        "state": "on",
        "attributes": {"friendly_name": "Kitchen"},
        "last_changed": "2026-07-28T10:00:00+00:00",
        "last_updated": "2026-07-28T10:00:00+00:00",
        "context": {"id": "context", "parent_id": null, "user_id": null}
    }]
    """.utf8)

    private func withDirectory(_ body: () throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try WatchHomeStatesCache.$directoryOverride.withValue(directory, operation: body)
    }

    @Test func hasNothingBeforeAnythingIsSaved() throws {
        try withDirectory {
            #expect(WatchHomeStatesCache.serverIds.isEmpty)
            #expect(WatchHomeStatesCache.load(serverId: "s1") == nil)
        }
    }

    @Test func whatIsSavedReadsBackAsTheEntitiesItWas() throws {
        try withDirectory {
            try WatchHomeStatesCache.save(states, serverId: "s1")

            let saved = try #require(WatchHomeStatesCache.load(serverId: "s1"))
            let entities = try WatchEntityStateFetcher.entities(from: saved)
            #expect(entities.map(\.entityId) == ["light.kitchen"])
            #expect(entities.map(\.state) == ["on"])
        }
    }

    @Test func theLastStatesSavedAreTheOnesKept() throws {
        try withDirectory {
            try WatchHomeStatesCache.save(Data("[]".utf8), serverId: "s1")
            try WatchHomeStatesCache.save(states, serverId: "s1")

            #expect(WatchHomeStatesCache.load(serverId: "s1") == states)
        }
    }

    @Test func keepsEachServersStatesApart() throws {
        try withDirectory {
            let serverId = "../a server/1.json"
            try WatchHomeStatesCache.save(states, serverId: serverId)
            try WatchHomeStatesCache.save(Data("[]".utf8), serverId: "s2")

            #expect(WatchHomeStatesCache.serverIds == [serverId, "s2"])
            #expect(WatchHomeStatesCache.load(serverId: serverId) == states)
            #expect(WatchHomeStatesCache.load(serverId: "s2") == Data("[]".utf8))
        }
    }

    @Test func removesTheServersThatAreGone() throws {
        try withDirectory {
            try WatchHomeStatesCache.save(states, serverId: "s1")
            try WatchHomeStatesCache.save(states, serverId: "s2")

            WatchHomeStatesCache.removeAll(except: ["s2", "s3"])

            #expect(WatchHomeStatesCache.serverIds == ["s2"])
            #expect(WatchHomeStatesCache.load(serverId: "s1") == nil)
        }
    }

    @Test func readsFromTheCachesUnlessToldOtherwise() {
        #expect(WatchHomeStatesCache.load(serverId: "no-such-server-\(UUID().uuidString)") == nil)
    }
}
