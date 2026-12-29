import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import XCTest

/// Servers whose pipeline can speak the response while the agent is still writing it announce the
/// audio URL in `run-start` and send `tts_start_streaming` once there is audio to play. Delegates that
/// play streamed audio get the URL then, instead of once the whole response is spoken at `tts-end`.
final class AssistServiceStreamedResponseAudioTests: XCTestCase {
    private var previousServers: ServerManager!
    private var previousCachedApis: [Identifier<Server>: HomeAssistantAPI]!
    private var connection: HAMockConnection!
    private var delegate: SpyAssistServiceDelegate!
    private var sut: AssistService!

    private let streamURL = URL(string: "http://homeassistant.invalid:8123/api/tts_proxy/stream.mp3")!

    override func setUp() {
        super.setUp()
        previousServers = Current.servers
        previousCachedApis = Current.cachedApis
        let servers = FakeServerManager()
        Current.servers = servers
        let server = servers.addFake()

        let api = HomeAssistantAPI(server: server)
        connection = HAMockConnection()
        api.connection = connection
        Current.cachedApis[server.identifier] = api

        delegate = SpyAssistServiceDelegate()
        sut = AssistService(server: server)
        sut.delegate = delegate
    }

    override func tearDown() {
        // Unanswered requests and subscriptions would keep the fake API alive into later tests.
        connection.pendingRequests.removeAll()
        connection.pendingSubscriptions.removeAll()
        Current.cachedApis = previousCachedApis
        Current.servers = previousServers
        sut = nil
        delegate = nil
        connection = nil
        super.tearDown()
    }

    func testStreamedAudioIsDeliveredWhenTheServerStartsSpeaking() throws {
        try startVoiceRun()
        try deliver(runStart(streamResponse: true))
        try deliver(sttEnd)
        XCTAssertEqual(delegate.mediaUrls, [])

        try deliver(intentProgress(["chat_log_delta": ["role": "assistant", "content": "It is sunny"]]))
        XCTAssertEqual(delegate.mediaUrls, [])

        try deliver(intentProgress(["tts_start_streaming": true]))
        XCTAssertEqual(delegate.mediaUrls, [streamURL])

        try deliver(intentProgress(["chat_log_delta": ["content": " and 21 degrees."]]))
        try deliver(intentEnd)
        try deliver(ttsEnd)

        XCTAssertEqual(delegate.mediaUrls, [streamURL])
        // `tts_start_streaming` carries no text, so it adds nothing to the streamed response.
        XCTAssertEqual(delegate.chunks, ["It is sunny", " and 21 degrees."])
    }

    func testResponseThatWasNotStreamedPlaysAtTtsEnd() throws {
        try startVoiceRun()
        try deliver(runStart(streamResponse: true))
        try deliver(intentEnd)
        XCTAssertEqual(delegate.mediaUrls, [])

        try deliver(ttsEnd)

        XCTAssertEqual(delegate.mediaUrls, [streamURL])
    }

    func testServerThatCannotStreamTheResponsePlaysAtTtsEnd() throws {
        try startVoiceRun()
        try deliver(runStart(streamResponse: false))
        try deliver(intentProgress(["tts_start_streaming": true]))
        XCTAssertEqual(delegate.mediaUrls, [])

        try deliver(ttsEnd)

        XCTAssertEqual(delegate.mediaUrls, [streamURL])
    }

    func testDelegateThatDoesNotPlayStreamedAudioGetsItAtTtsEnd() throws {
        delegate.playsStreamedResponseAudio = false
        try startVoiceRun()
        try deliver(runStart(streamResponse: true))
        try deliver(intentProgress(["tts_start_streaming": true]))
        XCTAssertEqual(delegate.mediaUrls, [])

        try deliver(ttsEnd)

        XCTAssertEqual(delegate.mediaUrls, [streamURL])
    }

    func testNextRunDoesNotReuseThePreviousStream() throws {
        try startVoiceRun()
        try deliver(runStart(streamResponse: true))
        try deliver(intentProgress(["tts_start_streaming": true]))

        sut.assist(source: .text(input: "And tomorrow?", pipelineId: nil, expectTTS: false))
        try XCTUnwrap(connection.pendingSubscriptions.last).initiated(.success(.dictionary([:])))
        try deliver(intentProgress(["tts_start_streaming": true]))

        XCTAssertEqual(delegate.mediaUrls, [streamURL])
    }

    func testCancelledRunForgetsTheStream() throws {
        try startVoiceRun()
        try deliver(runStart(streamResponse: true))
        sut.cancelRun()

        try deliver(intentProgress(["tts_start_streaming": true]))

        XCTAssertEqual(delegate.mediaUrls, [])
    }

    func testTtsOutputDecodesStreamResponse() throws {
        typealias TtsOutput = AssistResponse.AssistData.TtsOutput
        let streamed = try TtsOutput(data: .dictionary(["url": "/a.mp3", "stream_response": true]))
        XCTAssertTrue(streamed.streamResponse)
        XCTAssertEqual(streamed.urlPath, "/a.mp3")
        XCTAssertFalse(try TtsOutput(data: .dictionary(["url": "/a.mp3"])).streamResponse)
    }

    func testDefaultDelegateDoesNotPlayStreamedAudio() {
        XCTAssertFalse(DefaultDelegate().playsStreamedResponseAudio)
    }

    // MARK: - Helpers

    private func startVoiceRun() throws {
        sut.assist(source: .audio(pipelineId: nil, audioSampleRate: 16000, tts: true))
        try XCTUnwrap(connection.pendingSubscriptions.last).initiated(.success(.dictionary([:])))
    }

    private func deliver(_ data: HAData) throws {
        let subscription = try XCTUnwrap(connection.pendingSubscriptions.last)
        subscription.handler(subscription.cancellable, data)
    }

    private func event(_ type: String, _ data: [String: Any]) -> HAData {
        .dictionary([
            "type": type,
            "timestamp": "2026-12-10T10:00:00.000000+00:00",
            "data": data,
        ])
    }

    private func runStart(streamResponse: Bool) -> HAData {
        event("run-start", [
            "runner_data": ["stt_binary_handler_id": 1, "timeout": 300],
            "tts_output": [
                "token": "stream.mp3",
                "url": "/api/tts_proxy/stream.mp3",
                "mime_type": "audio/mpeg",
                "stream_response": streamResponse,
            ],
        ])
    }

    private var sttEnd: HAData {
        event("stt-end", ["stt_output": ["text": "What is the weather?"]])
    }

    private func intentProgress(_ data: [String: Any]) -> HAData {
        event("intent-progress", data)
    }

    private var intentEnd: HAData {
        event("intent-end", ["intent_output": [
            "conversation_id": "conversation-1",
            "response": ["speech": ["plain": ["speech": "It is sunny and 21 degrees."]]],
        ]])
    }

    private var ttsEnd: HAData {
        event("tts-end", ["tts_output": ["url": "/api/tts_proxy/stream.mp3"]])
    }

    private final class SpyAssistServiceDelegate: AssistServiceDelegate {
        var playsStreamedResponseAudio = true
        private(set) var mediaUrls: [URL] = []
        private(set) var chunks: [String] = []

        func didReceiveEvent(_ event: AssistEvent) {}
        func didReceiveSttContent(_ content: String) {}
        func didReceiveIntentEndContent(_ content: String) {}
        func didReceiveGreenLightForAudioInput() {}
        func didReceiveError(code: String, message: String) {}

        func didReceiveStreamResponseChunk(_ content: String) {
            chunks.append(content)
        }

        func didReceiveTtsMediaUrl(_ mediaUrl: URL) {
            mediaUrls.append(mediaUrl)
        }
    }

    private final class DefaultDelegate: AssistServiceDelegate {
        func didReceiveEvent(_ event: AssistEvent) {}
        func didReceiveSttContent(_ content: String) {}
        func didReceiveIntentEndContent(_ content: String) {}
        func didReceiveStreamResponseChunk(_ content: String) {}
        func didReceiveGreenLightForAudioInput() {}
        func didReceiveTtsMediaUrl(_ mediaUrl: URL) {}
        func didReceiveError(code: String, message: String) {}
    }
}
