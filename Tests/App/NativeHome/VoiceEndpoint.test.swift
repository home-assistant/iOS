import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The voice assistants' and Home Assistant Cloud's pages send two things over REST from their intent: a
/// sentence for an engine to speak, to `tts_get_url`, and that the server signs out of Cloud. Nothing else is
/// sent from it, a password least of all.
struct VoiceEndpointTests {
    @Test func theEndpointsAreNamedAsTheServerNamesThem() {
        #expect(VoiceEndpoint.allCases.map(\.rawValue) == ["tts_get_url", "cloud/logout"])
        #expect(VoiceEndpoint.textToSpeechURL.pathComponents == ["tts_get_url"])
        #expect(VoiceEndpoint.cloudLogout.pathComponents == ["cloud", "logout"])
        #expect(VoiceEndpoint.SpeechField.allCases.map(\.rawValue) == ["platform", "message", "language", "options"])
        #expect(VoiceEndpoint.voiceOption == "voice")
    }

    @Test func aSentenceToSpeakIsPosted() throws {
        let request = VoiceServerRequest.textToSpeechURL(
            platform: "tts.piper",
            message: "Hello",
            language: "en_US",
            voice: "amy"
        )
        let method = try #require(request.method)
        let path = try #require(request.path)
        #expect(VoiceEndpoint.endpoint(method: method.rawValue, path: path) == .textToSpeechURL)
        #expect(request.command == nil)
    }

    @Test(arguments: [
        ("GET", "tts_get_url"), ("DELETE", "tts_get_url"), ("post", "tts_get_url"), ("POST", "/tts_get_url"),
        ("POST", "tts_get_url?x=1"), ("POST", "tts_get_url/../config"), ("POST", "cloud/login"),
        ("GET", "cloud/logout"), ("POST", "cloud/logout/"), ("POST", "cloud/register_auto_login"),
        ("POST", "cloud/forgot_password"),
        ("POST", "cloud/google_actions/sync"), ("GET", "cloud/support_package"), ("POST", "services/tts/speak"),
        ("POST", ""),
    ])
    func nothingElseIsSent(method: String, path: String) {
        #expect(VoiceEndpoint.endpoint(method: method, path: path) == nil)
    }

    @Test func signingOutOfCloudIsPostedWithNothing() throws {
        let request = VoiceServerRequest.cloudLogout
        let method = try #require(request.method)
        let path = try #require(request.path)
        #expect(VoiceEndpoint.endpoint(method: method.rawValue, path: path) == .cloudLogout)
        #expect(VoiceEndpoint.cloudLogout.allows(body: [:]))
        #expect(!VoiceEndpoint.cloudLogout.allows(body: ["email": "a@example.com"]))

        let bodyJSON = try #require(request.data.jsonText)
        let taken = try VoiceRESTAppIntent.request(method: "POST", path: "cloud/logout", bodyJSON: bodyJSON)
        #expect(taken.endpoint == .cloudLogout)
        #expect(taken.body.isEmpty)
        #expect(throws: (any Error).self) {
            try VoiceRESTAppIntent.request(method: "POST", path: "cloud/logout", bodyJSON: #"{"a":1}"#)
        }
    }

    /// What carries an address, a password or a code is no App Intent's to send, nor is what no page sends.
    @Test func noneOfTheAccountsFormsIsAnEndpoint() {
        let others = VoiceServerRequest.notSentSamples.filter { $0.command == nil }
        #expect(!others.isEmpty)
        for request in VoiceServerRequest.cloudAccountSamples + others {
            let method = request.method?.rawValue ?? ""
            #expect(VoiceEndpoint.endpoint(method: method, path: request.path ?? "") == nil, "\(request.path ?? "")")
        }
    }

    @Test func aSentenceIsSentWithAnEngineAndNoOptionButAVoice() {
        let endpoint = VoiceEndpoint.textToSpeechURL
        #expect(endpoint.allows(body: ["platform": "tts.piper", "message": "Hello"]))
        #expect(endpoint.allows(body: ["platform": "tts.piper", "message": "Hello", "options": [String: Any]()]))
        #expect(endpoint.allows(body: [
            "platform": "tts.piper", "message": "Hello", "language": "en_US", "options": ["voice": "amy"],
        ]))
        #expect(!endpoint.allows(body: [:]))
        #expect(!endpoint.allows(body: ["platform": "tts.piper"]))
        #expect(!endpoint.allows(body: ["message": "Hello"]))
        #expect(!endpoint.allows(body: ["platform": 1, "message": "Hello"]))
        #expect(!endpoint.allows(body: ["platform": "tts.piper", "message": ["Hello"]]))
        #expect(!endpoint.allows(body: ["platform": "tts.piper", "message": "Hello", "language": 1]))
        #expect(!endpoint.allows(body: ["platform": "tts.piper", "message": "Hello", "cache": false]))
        #expect(!endpoint.allows(body: ["platform": "tts.piper", "message": "Hello", "options": "amy"]))
        #expect(!endpoint.allows(body: [
            "platform": "tts.piper", "message": "Hello", "options": ["voice": "amy", "preferred_format": "wav"],
        ]))
        #expect(!endpoint.allows(body: ["platform": "tts.piper", "message": "Hello", "options": ["voice": 1]]))
    }

    @Test func theIntentTakesWhatThePagesSendAndRefusesTheRest() throws {
        let request = VoiceServerRequest.textToSpeechURL(
            platform: "tts.piper",
            message: "Hello",
            language: nil,
            voice: nil
        )
        let bodyJSON = try #require(request.data.jsonText)
        let taken = try VoiceRESTAppIntent.request(method: "POST", path: "tts_get_url", bodyJSON: bodyJSON)
        #expect(taken.endpoint == .textToSpeechURL)
        #expect(taken.body["platform"] as? String == "tts.piper")
        #expect(taken.body["message"] as? String == "Hello")
        #expect((taken.body["options"] as? [String: Any])?.isEmpty == true)
        #expect(taken.body["language"] == nil)

        #expect(throws: (any Error).self) {
            try VoiceRESTAppIntent.request(method: "GET", path: "tts_get_url", bodyJSON: bodyJSON)
        }
        #expect(throws: (any Error).self) {
            try VoiceRESTAppIntent.request(
                method: "POST",
                path: "cloud/login",
                bodyJSON: #"{"email":"a@example.com","password":"s3cret"}"#
            )
        }
        #expect(throws: (any Error).self) {
            try VoiceRESTAppIntent.request(method: "POST", path: "tts_get_url", bodyJSON: "[]")
        }
        #expect(throws: (any Error).self) {
            try VoiceRESTAppIntent.request(method: "POST", path: "tts_get_url", bodyJSON: "not json")
        }
        #expect(throws: (any Error).self) {
            try VoiceRESTAppIntent.request(method: "POST", path: "tts_get_url", bodyJSON: #"{"platform":"tts.piper"}"#)
        }
    }
}
