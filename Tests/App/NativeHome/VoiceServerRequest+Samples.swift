import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared

extension VoiceServerRequest {
    /// A pipeline as its editor holds it with nothing but what the form requires: everything else
    /// is sent as `null`.
    static let sparseDraft = AssistPipelineDraft(
        name: "Kitchen",
        language: "en",
        conversationEngine: "conversation.home_assistant"
    )

    /// A pipeline with every field said.
    static let fullDraft = AssistPipelineDraft(
        name: "Living room",
        language: "nl",
        conversationEngine: "conversation.home_assistant",
        conversationLanguage: "nl",
        prefersLocalIntents: false,
        speechToTextEngine: "stt.faster_whisper",
        speechToTextLanguage: "nl",
        textToSpeechEngine: "tts.piper",
        textToSpeechLanguage: "nl_NL",
        textToSpeechVoice: "nl_NL-mls-medium",
        wakeWordEntity: "wake_word.openwakeword",
        wakeWordId: "ok_nabu"
    )

    /// Every preference of Home Assistant Cloud's set.
    static let fullPreferences = CloudPreferencesChange(
        isGoogleEnabled: true,
        isAlexaEnabled: false,
        reportsAlexaState: true,
        reportsGoogleState: false,
        googleSecureDevicesPin: "1234",
        textToSpeechDefaultVoice: CloudVoice(language: "en-US", voice: "JennyNeural"),
        allowsRemoteEnable: false,
        usesCloudIceServers: true
    )

    /// One of every request the voice assistants' and Cloud's pages make over the WebSocket, with and without
    /// what each can leave out.
    static var webSocketSamples: [VoiceServerRequest] {
        [
            .pipelines,
            .createPipeline(sparseDraft), .createPipeline(fullDraft),
            .updatePipeline(id: "01hz", sparseDraft), .updatePipeline(id: "01hz", fullDraft),
            .deletePipeline(id: "01hz"),
            .setPreferredPipeline(id: "01hz"),
            .pipelineLanguages,
            .assistDevices,
            .pipelineRuns(pipelineId: "01hz"),
            .pipelineRun(pipelineId: "01hz", runId: "r1"),
            .conversationAgents(language: "en", country: "NL"), .conversationAgents(language: nil, country: nil),
            .speechToTextEngines(language: "en", country: "NL"), .speechToTextEngines(language: nil, country: nil),
            .textToSpeechEngines(language: "en", country: "NL"), .textToSpeechEngines(language: nil, country: nil),
            .textToSpeechVoices(engineId: "tts.piper", language: "en_US"),
            .wakeWords(entityId: "wake_word.openwakeword"),
            .exposedEntities,
            .exposeEntities(assistants: ["conversation", "cloud.alexa"], entityIds: ["light.a"], shouldExpose: true),
            .exposeEntities(assistants: ["conversation"], entityIds: ["light.a", "light.b"], shouldExpose: false),
            .exposesNewEntities(assistant: "conversation"),
            .setExposesNewEntities(assistant: "conversation", true),
            .entityEntries(entityIds: ["light.a", "light.b"]),
            .cloudStatus, .cloudSubscription,
            .updateCloudPreferences(fullPreferences),
            .updateCloudPreferences(CloudPreferencesChange(isAlexaEnabled: true)),
            // A PIN that is taken away is said, as `null`.
            .updateCloudPreferences(CloudPreferencesChange(googleSecureDevicesPin: "")),
            .connectCloudRemote, .disconnectCloudRemote, .createCloudhook(webhookId: "w1"),
            .deleteCloudhook(webhookId: "w1"), .removeCloudData, .cloudTextToSpeechInfo, .attemptCloudAutoLogin,
            .resendCloudAutoLoginConfirmation, .cancelCloudAutoLogin, .webhooks,
        ]
    }

    /// What Cloud's account forms post, each with an address, a password or a code. None of it is sent
    /// from an App Intent.
    static var cloudAccountSamples: [VoiceServerRequest] {
        [
            .cloudLogin(email: "a@example.com", password: "s3cret", checksConnection: nil),
            .cloudLogin(email: "a@example.com", password: "s3cret", checksConnection: true),
            .cloudLoginCode(email: "a@example.com", code: "123456", checksConnection: nil),
            .cloudLoginCode(email: "a@example.com", code: "123456", checksConnection: false),
            .cloudForgotPassword(email: "a@example.com"), .cloudRegister(email: "a@example.com", password: "s3cret"),
        ]
    }

    /// Requests the kit defines that no drawn page sends: a satellite's settings, an entity's aliases, what
    /// Cloud's assistants say of an entity, its onboarding. None of them is sent.
    static var notSentSamples: [VoiceServerRequest] {
        [
            .pipeline(id: nil), .languageScores(language: "en", country: nil), .textToSpeechEngine(id: "tts.piper"),
            .wyomingInfo, .entityEntry(entityId: "light.a"), .setAliases(entityId: "light.a", aliases: ["Lamp", nil]),
            .satelliteConfiguration(entityId: "assist_satellite.a"),
            .setSatelliteWakeWords(entityId: "assist_satellite.a", wakeWordIds: ["ok_nabu"]),
            .testSatelliteConnection(entityId: "assist_satellite.a"),
            .alexaEntities, .alexaEntity(entityId: "light.a"),
            .syncAlexaEntities, .googleEntities, .googleEntity(entityId: "light.a"),
            .updateGoogleEntity(entityId: "light.a", disablesTwoFactor: true), .postponeCloudOnboarding,
            .completeCloudOnboarding(items: []), .syncGoogleEntities, .cloudSupportPackage,
        ]
    }

    /// The request's fields as the server is sent them, a `null` as `NSNull`.
    var sentFields: NSDictionary? {
        (data.jsonText ?? "").data(using: .utf8)
            .flatMap { try? JSONSerialization.jsonObject(with: $0) as? NSDictionary }
    }
}
