import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words the voice assistants' pages say in the app's language: in English each is the kit's own,
/// whatever it names or counts, so nothing the pages say changes with the translation's wiring.
///
/// Generated with the translation (`voice-gen/gen.py`) from the kit's declarations.
struct DashboardVoiceStringsAppTests {
    private static let app = DashboardVoiceStrings.app
    private static let kit = DashboardVoiceStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardVoiceStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardVoiceStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardVoiceStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.title, "title")
        same(\.cancel, "cancel")
        same(\.delete, "delete")
        same(\.duplicate, "duplicate")
        same(\.clear, "clear")
        same(\.close, "close")
        same(\.menu, "menu")
        same(\.ok, "ok")
        same(\.search, "search")
        same(\.failed, "failed")
        same(\.assistants, "assistants")
        same(\.learnHowItWorks, "learnHowItWorks")
        same(\.addAssistant, "addAssistant")
        same(\.exposedEntities, 0, "exposedEntities")
        same(\.exposedEntities, 1, "exposedEntities")
        same(\.exposedEntities, 2, "exposedEntities")
        same(\.exposedEntities, 7, "exposedEntities")
        same(\.assistDevicesCount, 0, "assistDevicesCount")
        same(\.assistDevicesCount, 1, "assistDevicesCount")
        same(\.assistDevicesCount, 2, "assistDevicesCount")
        same(\.assistDevicesCount, 7, "assistDevicesCount")
        same(\.startConversation, "startConversation")
        same(\.setAsPreferred, "setAsPreferred")
        same(\.debug, "debug")
        same(\.deleteConfirmTitle, "Alpha", "deleteConfirmTitle")
        same(\.deleteConfirmText, "Alpha", "deleteConfirmText")
        same(\.deleteErrorPreferred, "deleteErrorPreferred")
        same(\.duplicateName, "Alpha", "duplicateName")
        same(\.exposeNewEntities, "exposeNewEntities")
        same(\.exposeNewEntitiesInfo, "exposeNewEntitiesInfo")
        same(\.preferred, "preferred")
        same(\.preferredAssistant, "Alpha", "preferredAssistant")
        same(\.assistant, "assistant")
        same(\.discoverTitle, "discoverTitle")
        same(\.discoverAssistantsTitle, "discoverAssistantsTitle")
        same(\.discoverAssistantsText, "discoverAssistantsText")
        same(\.discoverSpeechTitle, "discoverSpeechTitle")
        same(\.discoverSpeechText, "discoverSpeechText")
        same(\.discoverRemoteTitle, "discoverRemoteTitle")
        same(\.discoverRemoteText, "discoverRemoteText")
        same(\.discoverAndMore, "discoverAndMore")
        same(\.discoverTry, "discoverTry")
        same(\.discoverSignIn, "discoverSignIn")
        same(\.addAssistantTitle, "addAssistantTitle")
        same(\.create, "create")
        same(\.update, "update")
        same(\.tryVoice, "tryVoice")
        same(\.addStreamingWakeWord, "addStreamingWakeWord")
        same(\.name, "name")
        same(\.language, "language")
        same(\.conversationAgent, "conversationAgent")
    }

    @Test func theWordsAreTheKitsInEnglish2() {
        same(\.preferLocalIntents, "preferLocalIntents")
        same(\.preferLocalIntentsDescription, "preferLocalIntentsDescription")
        same(\.speechToText, "speechToText")
        same(\.textToSpeech, "textToSpeech")
        same(\.voice, "voice")
        same(\.wakeWordEngine, "wakeWordEngine")
        same(\.wakeWord, "wakeWord")
        same(\.none, "none")
        same(\.stepConfigTitle, "stepConfigTitle")
        same(\.stepConfigDescription, "stepConfigDescription")
        same(\.stepConversationDescription, "stepConversationDescription")
        same(\.stepSpeechToTextDescription, "stepSpeechToTextDescription")
        same(\.stepTextToSpeechDescription, "stepTextToSpeechDescription")
        same(\.stepWakeWordTitle, "stepWakeWordTitle")
        same(\.stepWakeWordDescription, "stepWakeWordDescription")
        same(\.stepWakeWordNote, "stepWakeWordNote")
        same(\.noCloudMessage, "noCloudMessage")
        same(\.noCloudAction, "noCloudAction")
        same(\.unknownError, "unknownError")
        same(\.tryHeader, "tryHeader")
        same(\.tryMessage, "tryMessage")
        same(\.tryMessageExample, "tryMessageExample")
        same(\.tryMessagePlaceholder, "tryMessagePlaceholder")
        same(\.tryPlay, "tryPlay")
        same(\.tryUnableToLoad, "tryUnableToLoad")
        same(\.tryErrorPlaying, "tryErrorPlaying")
        same(\.devicesTitle, "devicesTitle")
        same(\.devicesDevice, "devicesDevice")
        same(\.devicesArea, "devicesArea")
        same(\.expose, "expose")
        same(\.unexpose, "unexpose")
        same(\.exposeEntities, "exposeEntities")
        same(\.aliases, "aliases")
        same(\.aliasesCount, 0, "aliasesCount")
        same(\.aliasesCount, 1, "aliasesCount")
        same(\.aliasesCount, 2, "aliasesCount")
        same(\.aliasesCount, 7, "aliasesCount")
        same(\.remove, "remove")
        same(\.searchEntities, 0, "searchEntities")
        same(\.searchEntities, 1, "searchEntities")
        same(\.searchEntities, 2, "searchEntities")
        same(\.searchEntities, 7, "searchEntities")
        same(\.exposeConfirmTitle, "exposeConfirmTitle")
        same(\.exposeConfirmText, 0, "Beta", "exposeConfirmText")
        same(\.exposeConfirmText, 1, "Beta", "exposeConfirmText")
        same(\.exposeConfirmText, 2, "Beta", "exposeConfirmText")
        same(\.exposeConfirmText, 7, "Beta", "exposeConfirmText")
        same(\.unexposeConfirmTitle, "unexposeConfirmTitle")
        same(\.unexposeConfirmText, 0, "Beta", "unexposeConfirmText")
        same(\.unexposeConfirmText, 1, "Beta", "unexposeConfirmText")
        same(\.unexposeConfirmText, 2, "Beta", "unexposeConfirmText")
        same(\.unexposeConfirmText, 7, "Beta", "unexposeConfirmText")
        same(\.manuallyConfigured, "manuallyConfigured")
        same(\.notSupported, "notSupported")
        same(\.exposeTo, "Alpha", "exposeTo")
        same(\.exposeCount, 0, "exposeCount")
        same(\.exposeCount, 1, "exposeCount")
        same(\.exposeCount, 2, "exposeCount")
        same(\.exposeCount, 7, "exposeCount")
        same(\.noExposedEntities, "noExposedEntities")
    }

    @Test func theWordsAreTheKitsInEnglish3() {
        same(\.noEntities, "noEntities")
        same(\.select, "select")
        same(\.done, "done")
        same(\.debugHeader, "debugHeader")
        same(\.debugNoRuns, "debugNoRuns")
        same(\.debugOlderRun, "debugOlderRun")
        same(\.debugNewerRun, "debugNewerRun")
        same(\.debugStartRun, "debugStartRun")
        same(\.debugErrorCode, "debugErrorCode")
        same(\.debugErrorEvents, "debugErrorEvents")
        same(\.debugErrorRuns, "debugErrorRuns")
        same(\.debugErrorAudio, "debugErrorAudio")
        same(\.debugErrorShowingRun, "debugErrorShowingRun")
        same(\.debugErrorTitle, "debugErrorTitle")
        same(\.debugNoEvents, "debugNoEvents")
        same(\.debugPlayAudio, "debugPlayAudio")
        same(\.debugStopAudio, "debugStopAudio")
        same(\.debugRaw, "debugRaw")
        same(\.debugRun, "debugRun")
        same(\.debugField, "engine", "debugField")
        same(\.debugField, "input", "debugField")
        same(\.debugField, "intent_input", "debugField")
        same(\.debugField, "tts_input", "debugField")
        same(\.debugField, "language", "debugField")
        same(\.debugField, "model", "debugField")
        same(\.debugField, "output", "debugField")
        same(\.debugField, "pipeline", "debugField")
        same(\.debugField, "prefer_local", "debugField")
        same(\.debugField, "processed_locally", "debugField")
        same(\.debugField, "response_type", "debugField")
        same(\.debugField, "timestamp", "debugField")
        same(\.debugField, "voice", "debugField")
        same(\.debugField, "conversation_id", "debugField")
        same(\.debugField, "", "debugField")
        same(\.debugStage, .ready, "debugStage")
        same(\.debugStage, .wakeWord, "debugStage")
        same(\.debugStage, .speechToText, "debugStage")
        same(\.debugStage, .intent, "debugStage")
        same(\.debugStage, .textToSpeech, "debugStage")
        same(\.debugStage, .done, "debugStage")
        same(\.debugStage, .error, "debugStage")
        same(\.debugStage, .unknown, "debugStage")
        same(\.debugSeconds, "Alpha", "debugSeconds")
        same(\.debugPipelineHeader, "debugPipelineHeader")
        same(\.debugRunText, "debugRunText")
        same(\.debugRunAudio, "debugRunAudio")
        same(\.debugRunAudioWithWake, "debugRunAudioWithWake")
        same(\.debugResponse, "debugResponse")
        same(\.debugSend, "debugSend")
        same(\.debugInputText, "debugInputText")
        same(\.debugRunAction, "debugRunAction")
        same(\.debugErrorStarting, "debugErrorStarting")
        same(\.debugAudioUnavailable, "debugAudioUnavailable")
    }

    /// The assistants are called by their products' names, which are the kit's in every language.
    @Test func theAssistantsNamesAreTheKits() {
        for assistant in VoiceAssistant.allCases {
            same(\.assistantName, assistant, "assistantName")
        }
    }

    /// The fields the debug page labels, by their keys in a run's events.
    @Test func theDebugFieldsAreNamedAsARunsEventsNameThem() {
        #expect(VoiceDebugField.allCases.map(\.rawValue) == [
            "engine", "input", "intent_input", "tts_input", "language", "model", "output", "pipeline",
            "prefer_local", "processed_locally", "response_type", "timestamp", "voice",
        ])
    }
}
