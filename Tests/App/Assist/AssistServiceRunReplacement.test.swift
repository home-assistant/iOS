import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import XCTest

/// A new run replaces the one in progress: the old subscription is dropped, which makes Home
/// Assistant cancel its run, and any of its events still on their way are ignored, so they cannot
/// replay an old response or end the new run.
final class AssistServiceRunReplacementTests: XCTestCase {
    private var previousServers: ServerManager!
    private var previousCachedApis: [Identifier<Server>: HomeAssistantAPI]!
    private var connection: HAMockConnection!
    private var delegate: SpyAssistServiceDelegate!
    private var sut: AssistService!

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
        connection.pendingRequests.removeAll()
        connection.pendingSubscriptions.removeAll()
        Current.cachedApis = previousCachedApis
        Current.servers = previousServers
        sut = nil
        delegate = nil
        connection = nil
        super.tearDown()
    }

    func testANewRunDropsThePreviousSubscription() throws {
        sut.assist(source: .audio(pipelineId: nil, audioSampleRate: 16000, tts: true))
        try XCTUnwrap(connection.pendingSubscriptions.last).initiated(.success(.dictionary([:])))
        XCTAssertTrue(connection.cancelledSubscriptions.isEmpty)

        sut.assist(source: .audio(pipelineId: nil, audioSampleRate: 16000, tts: true))

        XCTAssertEqual(connection.cancelledSubscriptions.count, 1)
    }

    func testEventsOfAReplacedRunAreIgnored() throws {
        sut.assist(source: .audio(pipelineId: nil, audioSampleRate: 16000, tts: true))
        let old = try XCTUnwrap(connection.pendingSubscriptions.last)
        old.initiated(.success(.dictionary([:])))

        sut.assist(source: .audio(pipelineId: nil, audioSampleRate: 16000, tts: true))
        let new = try XCTUnwrap(connection.pendingSubscriptions.last)
        new.initiated(.success(.dictionary([:])))
        new.handler(new.cancellable, event("run-start", ["runner_data": ["stt_binary_handler_id": 2]]))

        old.handler(old.cancellable, event("tts-end", ["tts_output": ["url": "/api/tts_proxy/old.mp3"]]))
        old.handler(old.cancellable, event("run-end", [:]))
        old.initiated(.failure(.external(.init(code: "late", message: "Late"))))

        XCTAssertEqual(delegate.events, [.runStart])
        XCTAssertTrue(delegate.mediaUrls.isEmpty)
        XCTAssertTrue(delegate.errors.isEmpty)

        // The new run still has its speech-to-text handler: audio keeps going to it.
        let requestsBefore = connection.pendingRequests.count
        sut.sendAudioData(Data([1, 2]))
        XCTAssertEqual(connection.pendingRequests.count, requestsBefore + 1)
    }

    func testTheLateResponseOfAReplacedPromptIsIgnored() throws {
        sut.assist(source: .text(input: "What is the weather?", pipelineId: nil, expectTTS: false))
        let old = try XCTUnwrap(connection.pendingSubscriptions.last)
        old.initiated(.success(.dictionary([:])))

        sut.assist(source: .text(input: "And tomorrow?", pipelineId: nil, expectTTS: false))
        old.handler(old.cancellable, event("intent-end", ["intent_output": [
            "conversation_id": "conversation",
            "response": ["speech": ["plain": ["speech": "It is sunny."]]],
        ]]))

        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertTrue(old.cancellable.wasCancelled)
    }

    func testANewRunForgetsTheQuestionOfThePreviousOne() throws {
        sut.assist(source: .text(input: "What is the weather?", pipelineId: nil, expectTTS: false))
        let old = try XCTUnwrap(connection.pendingSubscriptions.last)
        old.initiated(.success(.dictionary([:])))
        old.handler(old.cancellable, event("intent-end", ["intent_output": [
            "conversation_id": "conversation",
            "continue_conversation": true,
            "response": ["speech": ["plain": ["speech": "Anything else?"]]],
        ]]))
        XCTAssertTrue(sut.shouldStartListeningAgainAfterPlaybackEnd)

        sut.assist(source: .text(input: "No", pipelineId: nil, expectTTS: false))

        XCTAssertFalse(sut.shouldStartListeningAgainAfterPlaybackEnd)
    }

    private func event(_ type: String, _ data: [String: Any]) -> HAData {
        .dictionary(["type": type, "timestamp": "2026-12-11T10:00:00.000000+00:00", "data": data])
    }

    private final class SpyAssistServiceDelegate: AssistServiceDelegate {
        private(set) var events: [AssistEvent] = []
        private(set) var mediaUrls: [URL] = []
        private(set) var errors: [String] = []

        func didReceiveEvent(_ event: AssistEvent) {
            events.append(event)
        }

        func didReceiveSttContent(_ content: String) {}
        func didReceiveIntentEndContent(_ content: String) {}
        func didReceiveStreamResponseChunk(_ content: String) {}
        func didReceiveGreenLightForAudioInput() {}

        func didReceiveTtsMediaUrl(_ mediaUrl: URL) {
            mediaUrls.append(mediaUrl)
        }

        func didReceiveError(code: String, message: String) {
            errors.append(code)
        }
    }
}
