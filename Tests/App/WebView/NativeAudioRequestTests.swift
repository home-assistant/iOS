import Foundation
@testable import HomeAssistant
import Testing

struct NativeAudioRequestTests {
    private func request(
        _ type: String, payload: [String: Any] = [:], version: Int = 1
    ) throws -> NativeAudioRequest {
        try NativeAudioRequest(data: JSONSerialization.data(withJSONObject: [
            "version": version, "type": type, "payload": payload,
        ]))
    }

    @Test func decodesALazyQueueReplacementAndSelectedStartItem() throws {
        let decoded = try request("queue/replace", payload: [
            "items": [["id": "a", "title": "First"], ["id": "b", "title": "Second"]],
            "start_id": "b",
            "autoplay": false,
        ])
        guard case let .replace(queue, autoplay) = decoded else {
            Issue.record("Expected queue replacement")
            return
        }
        #expect(queue.currentID == "b")
        #expect(queue.items.count == 2)
        #expect(queue.currentItem?.resource == nil)
        #expect(!autoplay)
    }

    @Test func decodesAnExpiringResourceForTheCorrectSessionAndEntry() throws {
        let decoded = try request("queue/resource", payload: [
            "session_id": "session-a",
            "expected_revision": 5,
            "item_id": "b",
            "resource": [
                "url": "https://media.example/b.mp3?signature=temporary",
                "mime_type": "audio/mpeg",
                "expires_at": 200,
            ],
        ])
        guard case let .resource(sessionID, revision, itemID, resource) = decoded else {
            Issue.record("Expected resource update")
            return
        }
        #expect(sessionID == "session-a")
        #expect(revision == 5)
        #expect(itemID == "b")
        #expect(resource.mimeType == "audio/mpeg")
        #expect(resource.isExpired(at: Date(timeIntervalSince1970: 201)))
    }

    @Test func decodesStandardPlayMediaForAnExistingIdleSession() throws {
        let decoded = try request("play_media", payload: [
            "session_id": "session-a",
            "expected_revision": 1,
            "item": [
                "id": "request-1",
                "title": "Track",
                "resource": [
                    "url": "https://media.example/track.mp3",
                    "mime_type": "audio/mpeg",
                ],
            ],
        ])
        guard case let .playMedia(sessionID, revision, item) = decoded else {
            Issue.record("Expected a new media item")
            return
        }
        #expect(sessionID == "session-a")
        #expect(revision == 1)
        #expect(item.title == "Track")
        #expect(item.resource?.mimeType == "audio/mpeg")
    }

    @Test func rejectsInvalidControlArgumentsAndMissingOwnership() throws {
        #expect(throws: NativeAudioRequest.Failure.invalidRequest) {
            try request("pause")
        }
        #expect(throws: NativeAudioRequest.Failure.invalidRequest) {
            try request("seek", payload: ["session_id": "session-a", "position": -1])
        }
        #expect(throws: NativeAudioRequest.Failure.invalidRequest) {
            try request("volume", payload: ["session_id": "session-a", "volume": 2])
        }
        #expect(throws: NativeAudioRequest.Failure.invalidRequest) {
            try request("queue/remove", payload: ["session_id": "session-a", "ids": ["a"]])
        }
    }

    @Test func rejectsUnknownProtocolAndCommandsInsteadOfTreatingThemAsPlayback() throws {
        #expect(throws: NativeAudioRequest.Failure.unsupportedVersion) {
            try request("state", version: 2)
        }
        #expect(throws: NativeAudioRequest.Failure.unsupportedCommand) {
            try request("future-command", payload: ["session_id": "session-a"])
        }
    }
}
