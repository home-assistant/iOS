import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// What the pipeline's editor asks the server and sends it, and what the fixture server keeps.
@MainActor
struct DashboardVoicePagesTests {
    @Test func aNewPipelineIsFilledInByThePickersAndCreated() async {
        let server = DashboardVoicePreviewServer()
        let model = DashboardAssistPipelineEditorModel(
            pipelineId: nil,
            draft: .new(serverLanguage: "en", userLanguage: "nl")
        ) { server.answer($0) }
        await model.begin(country: "NL")
        #expect(server.requests.contains(.pipelineLanguages))
        #expect(server.requests.contains(.conversationAgents(language: "en", country: "NL")))
        #expect(model.languages == ["de", "en", "nl"])
        #expect(model.draft.conversationEngine == "conversation.home_assistant")
        #expect(model.draft.conversationLanguage == "en")
        #expect(model.conversationLanguages == ["en"])
        // Nothing can be sent before it has a name.
        #expect(!model.canSave)
        model.setName("Kitchen")
        #expect(model.canSave)
        await model.setTextToSpeechEngine("tts.piper")
        #expect(model.draft.textToSpeechLanguage == "en_US")
        #expect(model.draft.textToSpeechVoice == "en_US-amy-medium")
        #expect(await model.save())
        #expect(server.requests.last == .createPipeline(model.draft))
        #expect(VoiceAssistPipelines(value: server.pipelines).pipelines.map(\.name) == [
            "Home Assistant",
            "Local",
            "Kitchen",
        ])
    }

    @Test func anExistingPipelineIsSentOnlyOnceChanged() async throws {
        let server = DashboardVoicePreviewServer()
        let pipeline = try #require(
            VoiceAssistPipelines(value: server.pipelines).pipeline(DashboardVoicePreviewFixtures.localId)
        )
        let model = DashboardAssistPipelineEditorModel(pipelineId: pipeline.id, draft: pipeline.draft) {
            server.answer($0)
        }
        await model.begin(country: nil)
        #expect(!model.isDirty)
        #expect(!model.canSave)
        model.setSpeechToTextEngine(nil)
        #expect(model.isDirty)
        #expect(await model.save())
        #expect(server.requests.last == .updatePipeline(id: pipeline.id, model.draft))
        #expect(!model.isDirty)
    }

    @Test func aRefusalIsKeptForThePageToSay() async {
        let server = DashboardVoicePreviewServer()
        let model = DashboardAssistPipelineEditorModel(
            pipelineId: nil,
            draft: AssistPipelineDraft(
                name: "Kitchen",
                language: "en",
                conversationEngine: "conversation.home_assistant"
            )
        ) { server.answer($0) }
        server.failure = DashboardPanelError(message: "Invalid pipeline")
        #expect(await !model.save())
        #expect(model.error == "Invalid pipeline")
    }

    @Test func theFixtureServerKeepsWhatThePagesChange() {
        let server = DashboardVoicePreviewServer()
        _ = server.answer(.setPreferredPipeline(id: DashboardVoicePreviewFixtures.localId))
        #expect(VoiceAssistPipelines(value: server.pipelines).preferredId == DashboardVoicePreviewFixtures.localId)
        _ = server.answer(.deletePipeline(id: DashboardVoicePreviewFixtures.homeAssistantId))
        #expect(
            VoiceAssistPipelines(value: server.pipelines).pipelines
                .map(\.id) == [DashboardVoicePreviewFixtures.localId]
        )
        _ = server.answer(.exposeEntities(
            assistants: ["conversation"],
            entityIds: ["light.ceiling"],
            shouldExpose: false
        ))
        #expect(!ExposedEntities(value: server.exposedEntities).entityIds(exposedTo: .assist).contains("light.ceiling"))
        _ = server.answer(.setExposesNewEntities(assistant: "conversation", false))
        #expect(server.answer(.exposesNewEntities(assistant: "conversation")) == .success(["expose_new": false]))
    }
}
