import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the voice assistants' pages ask of the server over the WebSocket: each request goes out as
/// its own command with its own fields (a `null` as `null`), once when it changes something, and
/// comes back as the server's reply or what it said went wrong. A pipeline's run is followed
/// until it ends, and asked for once.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientVoiceTests {
    @Test func everyRequestIsSentAsItsCommandWithItsFields() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["command": request.type.command]))
        })
        for request in VoiceServerRequest.webSocketSamples {
            let name = try #require(request.command)
            let reply = try await stub.client.voice(request).get()
            #expect(reply["command"] == .string(name))
            let sent = try #require(stub.connection.sent.last)
            #expect(sent.type.command == name)
            // Field for field, as the pages give them.
            let fields = try #require(request.sentFields)
            #expect(NSDictionary(dictionary: sent.data) == fields, "\(name)")
            // A change is sent once: it is not sent again when the connection comes back.
            #expect(sent.shouldRetry == !request.changesServer, "\(name)")
        }
        #expect(stub.sentCommands.count == VoiceServerRequest.webSocketSamples.count)
    }

    /// A new pipeline is sent whole: what it does without is `null`, not left out.
    @Test func aPipelineIsSentWithAllTwelveFieldsTheEmptyOnesAsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        _ = await stub.client.voice(.createPipeline(VoiceServerRequest.sparseDraft))
        let created = try #require(stub.sentData(.createAssistPipeline))
        #expect(Set(created.keys) == AssistPipelineField.names)
        #expect(created["name"] as? String == "Kitchen")
        #expect(created["language"] as? String == "en")
        #expect(created["conversation_engine"] as? String == "conversation.home_assistant")
        for field in [
            "conversation_language",
            "stt_engine",
            "stt_language",
            "tts_engine",
            "tts_language",
            "tts_voice",
            "wake_word_entity",
            "wake_word_id",
        ] {
            #expect(created[field] is NSNull, "\(field)")
        }

        _ = await stub.client.voice(.updatePipeline(id: "01hz", VoiceServerRequest.sparseDraft))
        let updated = try #require(stub.sentData(.updateAssistPipeline))
        #expect(Set(updated.keys) == AssistPipelineField.names.union(["pipeline_id"]))
        #expect(updated["pipeline_id"] as? String == "01hz")
        #expect(updated["wake_word_id"] is NSNull)
    }

    @Test func aRequestTheServerAnswersNothingToIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let reply = try await stub.client.voice(.deletePipeline(id: "01hz")).get()
        #expect(reply == .null)
    }

    @Test func aRefusedRequestSaysWhatTheServerSaid() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "not_allowed", message: "Tried to delete preferred pipeline")))
        })
        let result = await stub.client.voice(.deletePipeline(id: "01hz"))
        guard case let .failure(error) = result else {
            Issue.record("Expected a failure, got \(result)")
            return
        }
        #expect(error.message?.contains("Tried to delete preferred pipeline") == true)
    }

    /// What no drawn page sends (a satellite's settings, an entity's aliases, what Cloud's assistants say of
    /// an entity) is not sent at all.
    @Test func whatIsNoneOfThePagesRequestsIsNotSent() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        for request in VoiceServerRequest.notSentSamples {
            let result = await stub.client.voice(request)
            #expect(result == .failure(DashboardPanelError(message: nil)), "\(request)")
        }
        #expect(stub.sentCommands.isEmpty)
    }

    /// Preferences with none that changes would ask Cloud for nothing: they are not sent.
    @Test func cloudsPreferencesWithNothingChangedAreNotSent() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let result = await stub.client.voice(.updateCloudPreferences(CloudPreferencesChange()))
        #expect(throws: DashboardPanelError.self) { try result.get() }
        #expect(stub.sentCommands.isEmpty)
    }

    // MARK: - A pipeline's run

    @Test func aRunIsFollowedUntilItEnds() async throws {
        let events: [[String: Any]] = [
            ["type": "run-start", "data": ["pipeline": "01hz"], "timestamp": "2026-12-22T10:00:00+00:00"],
            ["type": "intent-start", "data": ["engine": "conversation.home_assistant"]],
            ["type": "error", "data": ["code": "intent-failed", "message": "No"]],
            ["type": "run-end", "data": NSNull()],
            ["type": "intent-end", "data": [String: Any]()],
        ]
        let stub = DashboardTestServer.install(events: ["assist_pipeline/run": events])
        let options = PipelineRunOptions(text: "turn on the lights", pipelineId: "01hz")

        var types: [String] = []
        for await message in stub.client.voiceEvents(.runPipeline(options)) {
            types.append(message["type"]?.stringValue ?? "")
        }

        // The stream ends with the run, whatever the server says after.
        #expect(types == ["run-start", "intent-start", "error", "run-end"])
        let sent = try #require(stub.connection.subscriptions.first)
        #expect(sent.type.command == "assist_pipeline/run")
        #expect(sent.data["start_stage"] as? String == "intent")
        #expect(sent.data["end_stage"] as? String == "intent")
        #expect((sent.data["input"] as? [String: Any])?["text"] as? String == "turn on the lights")
        #expect(sent.data["pipeline"] as? String == "01hz")
        // A conversation that starts is said so, as `null`.
        #expect(sent.data["conversation_id"] is NSNull)
        #expect(sent.data.count == 5)
        // The sentence is acted on: the run is not asked for again when the connection comes back.
        #expect(!sent.shouldRetry)
        #expect(stub.connection.subscriptions.count == 1)
    }

    @Test func aRunGoesOnWithItsConversation() async throws {
        let stub = DashboardTestServer.install(events: ["assist_pipeline/run": [["type": "run-end"]]])
        let options = PipelineRunOptions(
            startStage: .intent,
            endStage: .textToSpeech,
            text: "and the kitchen",
            conversationId: "c1"
        )
        for await _ in stub.client.voiceEvents(.runPipeline(options)) {}
        let sent = try #require(stub.connection.subscriptions.first)
        #expect(sent.data["conversation_id"] as? String == "c1")
        #expect(sent.data["end_stage"] as? String == "tts")
        // The preferred pipeline is run when none is named.
        #expect(sent.data["pipeline"] == nil)
    }

    /// The connection drops while the sentence is acted on: the run ends there, and is not asked for again.
    @Test func aRunEndsWhenTheConnectionDrops() async {
        let stub = DashboardTestServer.install(events: ["assist_pipeline/run": [["type": "run-start"]]])
        var types: [String] = []
        for await message in stub.client.voiceEvents(.runPipeline(PipelineRunOptions(text: "hello"))) {
            types.append(message["type"]?.stringValue ?? "")
            stub.connection.state = .disconnected(reason: .disconnected)
            NotificationCenter.default.post(
                name: HAConnectionState.didTransitionToStateNotification,
                object: stub.connection
            )
        }
        #expect(types == ["run-start"])
        #expect(stub.connection.subscriptions.count == 1)
    }

    @Test func aRefusedRunFinishes() async {
        let stub = DashboardTestServer.install()
        var messages: [HADashboardValue] = []
        for await message in stub.client.voiceEvents(.runPipeline(PipelineRunOptions(text: "hello"))) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
    }

    @Test func nothingIsRunOnAServerThatCannotBeReached() async {
        let client = DashboardServerClient(server: DashboardTestServer.installUnreachable())
        var messages: [HADashboardValue] = []
        for await message in client.voiceEvents(.runPipeline(PipelineRunOptions(text: "hello"))) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
    }

    /// Signing in to Cloud and out of it is followed for as long as the page asks, and asked for again when
    /// the connection comes back: nothing is started by it. What ends a pipeline's run does not end it.
    @Test func cloudsSignInIsFollowedUntilThePageLetsGo() async throws {
        let events: [[String: Any]] = [["type": "logout"], ["type": "run-end"], ["type": "login"]]
        let stub = DashboardTestServer.install(events: ["cloud/subscribe_events": events])

        var types: [String] = []
        for await message in stub.client.voiceEvents(.cloudEvents) {
            types.append(message["type"]?.stringValue ?? "")
            if types.count == events.count {
                break
            }
        }

        #expect(types == ["logout", "run-end", "login"])
        let sent = try #require(stub.connection.subscriptions.first)
        #expect(sent.type.command == "cloud/subscribe_events")
        #expect(sent.data.isEmpty)
        #expect(sent.shouldRetry)
        #expect(stub.connection.subscriptions.count == 1)
    }

    /// A server without Cloud refuses it, and the page then waits for nothing.
    @Test func aRefusedFollowingOfCloudFinishes() async {
        let stub = DashboardTestServer.install()
        var messages: [HADashboardValue] = []
        for await message in stub.client.voiceEvents(.cloudEvents) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
    }

    /// A conversation's log and a satellite's wake word are no drawn page's.
    @Test(arguments: [
        VoiceServerSubscription.chatLog(conversationId: "c1"), .interceptWakeWord(entityId: "assist_satellite.a"),
    ])
    func nothingElseIsFollowed(subscription: VoiceServerSubscription) async {
        let stub = DashboardTestServer.install(events: [subscription.command: [["type": "login"]]])
        var messages: [HADashboardValue] = []
        for await message in stub.client.voiceEvents(subscription) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
        #expect(stub.connection.subscriptions.isEmpty)
    }

    @Test func aRunAndCloudsSignInAreTheOnlySubscriptionsOfThePages() {
        #expect(DashboardServerClient.voiceSubscriptions == [.assistPipelineRun, .cloudEvents])
        #expect(VoiceServerSubscription.cloudEvents.command == DashboardServerSubscription.cloudEvents.rawValue)
        #expect(!DashboardServerSubscription.cloudEvents.startsOnServer)
        #expect(DashboardServerSubscription.assistPipelineRun.rawValue == "assist_pipeline/run")
        #expect(VoiceServerSubscription.runPipeline(PipelineRunOptions(text: "")).command == "assist_pipeline/run")
    }

    @Test func aRunsLastMessageIsItsEnd() {
        #expect(DashboardServerClient.endsPipelineRun(["type": "run-end"]))
        #expect(!DashboardServerClient.endsPipelineRun(["type": "error"]))
        #expect(!DashboardServerClient.endsPipelineRun(["type": "intent-end"]))
        #expect(!DashboardServerClient.endsPipelineRun(["type": "something-new"]))
        #expect(!DashboardServerClient.endsPipelineRun([:]))
        #expect(!DashboardServerClient.endsPipelineRun(.null))
    }
}
