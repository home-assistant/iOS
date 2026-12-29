import Foundation
import HAKit
import Testing
@testable import TVApp

/// What the TV makes of the server's side of a camera's WebRTC stream.
@MainActor
struct TVCameraSignalTests {
    private func signal(_ value: [String: Any]) -> TVCameraSignal {
        TVCameraSignal(data: HAData(value: value))
    }

    @Test func readsEachKindOfEvent() {
        #expect(signal(["type": "session", "session_id": "abc"]) == .session(id: "abc"))
        #expect(signal(["type": "answer", "answer": "v=0"]) == .answer(sdp: "v=0"))
        #expect(signal(["type": "error", "code": "x", "message": "No"]) == .error(message: "No"))
        #expect(signal(["type": "something_new"]) == .unknown)
    }

    @Test func aCandidateSaysWhichStreamItIsFor() {
        let candidate: [String: Any] = ["candidate": "candidate:1", "sdpMid": "1", "sdpMLineIndex": 1]
        #expect(
            signal(["type": "candidate", "candidate": candidate])
                == .candidate(sdp: "candidate:1", mid: "1", lineIndex: 1)
        )
    }

    /// It would not be taken without one of the two.
    @Test func aCandidateThatDoesNotSayIsForTheFirst() {
        #expect(
            signal(["type": "candidate", "candidate": ["candidate": "candidate:1"]])
                == .candidate(sdp: "candidate:1", mid: "0", lineIndex: 0)
        )
    }

    @Test func theEndOfTheCandidatesIsNothingToActOn() {
        #expect(signal(["type": "candidate", "candidate": ["candidate": ""]]) == .unknown)
    }

    @Test func iceServersAreOneAddressOrSeveral() {
        let configuration = TVCameraClientConfiguration(data: HAData(value: [
            "configuration": ["iceServers": [
                ["urls": "stun:a"],
                ["urls": ["turn:b", "turn:c"], "username": "me", "credential": "secret"],
                ["username": "nowhere"],
            ]],
            "dataChannel": "events",
        ]))
        #expect(configuration.iceServers == [
            .init(urls: ["stun:a"], username: nil, credential: nil),
            .init(urls: ["turn:b", "turn:c"], username: "me", credential: "secret"),
        ])
        #expect(configuration.dataChannel == "events")
    }

    @Test func candidatesWaitForTheSession() {
        let sender = TVCameraCandidateSender()
        var sent: [String?] = []
        sender.add(["candidate": "1"])
        #expect(sent.isEmpty)
        sender.begin { sent.append($0["candidate"] as? String) }
        sender.add(["candidate": "2"])
        #expect(sent == ["1", "2"])
    }
}
