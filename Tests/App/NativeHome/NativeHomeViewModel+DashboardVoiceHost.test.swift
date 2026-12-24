import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home carries the voice assistants' pages' requests to its server for an
/// administrator and sends nothing of theirs for anybody else, starts a conversation in the app's
/// own Assist, and says where on the server a spoken sentence's audio is.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardVoiceHostTests {
    private func viewModel(isAdmin: Bool) async -> (NativeHomeViewModel, NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "assist_pipeline/pipeline/list":
                HAData(value: ["pipelines": [["id": "01hz", "name": "Kitchen"]], "preferred_pipeline": "01hz"])
            case "assist_pipeline/pipeline/delete": HAData(value: NSNull())
            default: home(request)
            }
        }
        return await (stub.loadedViewModel(), stub)
    }

    @Test func anAdministratorsRequestGoesToTheServer() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        let reply = try await viewModel.voice(.pipelines).get()

        #expect(reply["preferred_pipeline"] == "01hz")
        #expect(stub.connection.sentCommands.contains("assist_pipeline/pipeline/list"))
    }

    @Test(arguments: [
        VoiceServerRequest.pipelines,
        .deletePipeline(id: "01hz"),
        .exposeEntities(assistants: ["conversation"], entityIds: ["light.a"], shouldExpose: true),
        .textToSpeechURL(platform: "tts.piper", message: "Hello", language: nil, voice: nil),
        .cloudStatus,
    ])
    func nothingIsSentForAnybodyElse(request: VoiceServerRequest) async {
        let (viewModel, stub) = await viewModel(isAdmin: false)
        let sentBefore = stub.connection.sentCommands.count

        let result = await viewModel.voice(request)

        #expect(result == .failure(DashboardPanelError(message: nil)))
        #expect(stub.connection.sentCommands.count == sentBefore)
    }

    /// Signing the server in to Cloud is an administrator's: nobody else's address or password leaves the app.
    @Test func nobodyElseSignsInToCloud() async {
        let (viewModel, stub) = await viewModel(isAdmin: false)
        let sentBefore = stub.connection.sentCommands.count

        for request in VoiceServerRequest.cloudAccountSamples {
            let answer = await viewModel.cloudAccount(request)
            #expect(answer == .failure(VoiceServerError()))
        }

        #expect(stub.connection.sentCommands.count == sentBefore)
    }

    /// An administrator's goes on to the server's client, which posts nothing but the account's forms.
    @Test func anAdministratorsFormIsTheClientsToSend() async {
        let (viewModel, _) = await viewModel(isAdmin: true)

        let answer = await viewModel.cloudAccount(.cloudStatus)
        #expect(answer == .failure(VoiceServerError()))
    }

    @Test func nobodyElseRunsAPipeline() async {
        let (viewModel, stub) = await viewModel(isAdmin: false)

        var messages: [HADashboardValue] = []
        for await message in viewModel.voiceEvents(.runPipeline(PipelineRunOptions(text: "turn off everything"))) {
            messages.append(message)
        }

        #expect(messages.isEmpty)
        #expect(!stub.connection.subscriptions.contains { $0.type.command == "assist_pipeline/run" })
    }

    @Test func anAdministratorRunsAPipeline() async {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        // Read for as long as it takes the run to reach the server, then let go of.
        let reading = Task {
            for await _ in viewModel.voiceEvents(.runPipeline(PipelineRunOptions(text: "hello"))) {}
        }
        var isRun = false
        for _ in 0 ..< 200 where !isRun {
            try? await Task.sleep(for: .milliseconds(5))
            isRun = stub.connection.subscriptions.contains { $0.type.command == "assist_pipeline/run" }
        }
        reading.cancel()

        #expect(isRun)
    }

    @Test func aConversationStartsInTheAppsAssistOnThePipeline() async throws {
        let (viewModel, _) = await viewModel(isAdmin: true)

        viewModel.startConversation(pipelineId: "01hz")

        let assist = try #require(viewModel.router.assist)
        #expect(assist.pipelineId == "01hz")
        // It waits to be talked to, and talks to the server whose pages are shown.
        #expect(!assist.startsListening)
        #expect(assist.serverIdentifier == nil)
    }

    @Test func aConversationWithNoPipelineNamedIsThePreferredOnes() async throws {
        let (viewModel, _) = await viewModel(isAdmin: true)

        viewModel.startConversation(pipelineId: nil)

        let assist = try #require(viewModel.router.assist)
        #expect(assist.pipelineId.isEmpty)
    }

    /// What "Try voice" and a run's spoken answer play: the path the server gives is one it serves
    /// to anybody who has it (its name is the secret), so it is played as it is, under the
    /// server's address.
    @Test(arguments: [
        (
            "http://homeassistant.invalid:8123",
            "/api/tts_proxy/3f2a_en-us_c1b2_tts.piper.mp3",
            "http://homeassistant.invalid:8123/api/tts_proxy/3f2a_en-us_c1b2_tts.piper.mp3"
        ),
        (
            "https://ha.example.com/",
            "/api/tts_proxy/3f2a_nl-nl_-_cloud.mp3",
            "https://ha.example.com/api/tts_proxy/3f2a_nl-nl_-_cloud.mp3"
        ),
        (
            "https://example.com/ha",
            "/api/tts_proxy/kT9x-Zq_1.flac",
            "https://example.com/ha/api/tts_proxy/kT9x-Zq_1.flac"
        ),
        (
            "https://abcdef.ui.nabu.casa",
            "/api/tts_proxy/3f2a.mp3?authSig=eyJ.x.y",
            "https://abcdef.ui.nabu.casa/api/tts_proxy/3f2a.mp3?authSig=eyJ.x.y"
        ),
    ])
    func aSpokenSentencesPathIsAnAddressUnderTheServers(base: String, path: String, expected: String) throws {
        let base = try #require(URL(string: base))
        let url = try #require(NativeHomeViewModel.serverURL(path, base: base))
        #expect(url.absoluteString == expected)
        #expect(url.scheme != nil)
        #expect(url.host != nil)
    }

    @Test func theHostSaysWhereASpokenSentenceIsOnItsServer() async throws {
        let (viewModel, _) = await viewModel(isAdmin: true)

        // Hoisted: the formatter makes `try #require(await …)` into something that does not compile.
        let underTheServer = await viewModel.serverURL("/api/tts_proxy/3f2a_en-us_c1b2_tts.piper.mp3")
        let relative = try #require(underTheServer)
        let expected = "http://homeassistant.invalid:8123/api/tts_proxy/3f2a_en-us_c1b2_tts.piper.mp3"
        #expect(relative.absoluteString == expected)

        // An address the server gives in full is played as it is.
        let givenInFull = await viewModel.serverURL("https://ha.example.com/api/tts_proxy/3f2a.mp3")
        let absolute = try #require(givenInFull)
        #expect(absolute.absoluteString == "https://ha.example.com/api/tts_proxy/3f2a.mp3")
    }
}
