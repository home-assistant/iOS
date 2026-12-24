import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Voice

extension DashboardVoiceStrings {
    /// The voice assistants' pages' words in the user's language, from the app's translations. The
    /// assistants' names are products' names, which are left as the kit has them.
    static var app: DashboardVoiceStrings {
        var strings = DashboardVoiceStrings()
        strings.title = Words.title
        strings.cancel = Words.cancel
        strings.delete = Words.delete
        strings.duplicate = Words.duplicate
        strings.clear = Words.clear
        strings.close = Words.close
        strings.menu = Words.menu
        strings.ok = Words.ok
        strings.search = Words.search
        strings.failed = Words.failed
        strings.assistants = Words.assistants
        strings.learnHowItWorks = Words.learnHowItWorks
        strings.addAssistant = Words.addAssistant
        strings.exposedEntities = { $0 == 1 ? Words.ExposedEntities.one($0) : Words.ExposedEntities.other($0) }
        strings.assistDevicesCount = { $0 == 1 ? Words.AssistDevicesCount.one($0) : Words.AssistDevicesCount.other($0) }
        strings.startConversation = Words.startConversation
        strings.setAsPreferred = Words.setAsPreferred
        strings.debug = Words.debug
        strings.deleteConfirmTitle = { Words.deleteConfirmTitle($0) }
        strings.deleteConfirmText = { Words.deleteConfirmText($0) }
        strings.deleteErrorPreferred = Words.deleteErrorPreferred
        strings.duplicateName = { Words.duplicateName($0) }
        strings.exposeNewEntities = Words.exposeNewEntities
        strings.exposeNewEntitiesInfo = Words.exposeNewEntitiesInfo
        strings.preferred = Words.preferred
        strings.preferredAssistant = { Words.preferredAssistant($0) }
        strings.assistant = Words.assistant
        strings.discoverTitle = Words.discoverTitle
        strings.discoverAssistantsTitle = Words.discoverAssistantsTitle
        strings.discoverAssistantsText = Words.discoverAssistantsText
        strings.discoverSpeechTitle = Words.discoverSpeechTitle
        strings.discoverSpeechText = Words.discoverSpeechText
        strings.discoverRemoteTitle = Words.discoverRemoteTitle
        strings.discoverRemoteText = Words.discoverRemoteText
        strings.discoverAndMore = Words.discoverAndMore
        strings.discoverTry = Words.discoverTry
        strings.discoverSignIn = Words.discoverSignIn
        strings.addAssistantTitle = Words.addAssistantTitle
        strings.create = Words.create
        strings.update = Words.update
        strings.tryVoice = Words.tryVoice
        strings.addStreamingWakeWord = Words.addStreamingWakeWord
        strings.name = Words.name
        strings.language = Words.language
        strings.conversationAgent = Words.conversationAgent
        strings.preferLocalIntents = Words.preferLocalIntents
        strings.preferLocalIntentsDescription = Words.preferLocalIntentsDescription
        strings.speechToText = Words.speechToText
        strings.textToSpeech = Words.textToSpeech
        strings.voice = Words.voice
        strings.wakeWordEngine = Words.wakeWordEngine
        strings.wakeWord = Words.wakeWord
        strings.none = Words.none
        strings.stepConfigTitle = Words.stepConfigTitle
        strings.stepConfigDescription = Words.stepConfigDescription
        strings.stepConversationDescription = Words.stepConversationDescription
        strings.stepSpeechToTextDescription = Words.stepSpeechToTextDescription
        strings.stepTextToSpeechDescription = Words.stepTextToSpeechDescription
        strings.stepWakeWordTitle = Words.stepWakeWordTitle
        strings.stepWakeWordDescription = Words.stepWakeWordDescription
        strings.stepWakeWordNote = Words.stepWakeWordNote
        strings.noCloudMessage = Words.noCloudMessage
        strings.noCloudAction = Words.noCloudAction
        strings.unknownError = Words.unknownError
        strings.tryHeader = Words.tryHeader
        strings.tryMessage = Words.tryMessage
        strings.tryMessageExample = Words.tryMessageExample
        strings.tryMessagePlaceholder = Words.tryMessagePlaceholder
        strings.tryPlay = Words.tryPlay
        strings.tryUnableToLoad = Words.tryUnableToLoad
        strings.tryErrorPlaying = Words.tryErrorPlaying
        strings.devicesTitle = Words.devicesTitle
        strings.devicesDevice = Words.devicesDevice
        strings.devicesArea = Words.devicesArea
        strings.expose = Words.expose
        strings.unexpose = Words.unexpose
        strings.exposeEntities = Words.exposeEntities
        strings.aliases = Words.aliases
        strings.aliasesCount = { Words.aliasesCount($0) }
        strings.remove = Words.remove
        strings.searchEntities = { $0 == 1 ? Words.SearchEntities.one($0) : Words.SearchEntities.other($0) }
        strings.exposeConfirmTitle = Words.exposeConfirmTitle
        strings.exposeConfirmText = { Words.exposeConfirmText($0, $1) }
        strings.unexposeConfirmTitle = Words.unexposeConfirmTitle
        strings.unexposeConfirmText = { Words.unexposeConfirmText($0, $1) }
        strings.manuallyConfigured = Words.manuallyConfigured
        strings.notSupported = Words.notSupported
        strings.exposeTo = { Words.exposeTo($0) }
        strings.exposeCount = { $0 == 1 ? Words.ExposeCount.one($0) : Words.ExposeCount.other($0) }
        strings.noExposedEntities = Words.noExposedEntities
        strings.noEntities = Words.noEntities
        strings.select = Words.select
        strings.done = Words.done
        strings.debugHeader = Words.debugHeader
        strings.debugNoRuns = Words.debugNoRuns
        strings.debugOlderRun = Words.debugOlderRun
        strings.debugNewerRun = Words.debugNewerRun
        strings.debugStartRun = Words.debugStartRun
        strings.debugErrorCode = Words.debugErrorCode
        strings.debugErrorEvents = Words.debugErrorEvents
        strings.debugErrorRuns = Words.debugErrorRuns
        strings.debugErrorAudio = Words.debugErrorAudio
        strings.debugErrorShowingRun = Words.debugErrorShowingRun
        strings.debugErrorTitle = Words.debugErrorTitle
        strings.debugNoEvents = Words.debugNoEvents
        strings.debugPlayAudio = Words.debugPlayAudio
        strings.debugStopAudio = Words.debugStopAudio
        strings.debugRaw = Words.debugRaw
        strings.debugRun = Words.debugRun
        strings.debugField = { VoiceDebugField(rawValue: $0)?.label ?? $0 }
        strings.debugStage = { stage in
            switch stage {
            case .wakeWord: Words.DebugStage.wakeWord
            case .speechToText: Words.DebugStage.speechToText
            case .intent: Words.DebugStage.intent
            case .textToSpeech: Words.DebugStage.textToSpeech
            default: stage.rawValue
            }
        }
        strings.debugSeconds = { Words.debugSeconds($0) }
        strings.debugPipelineHeader = Words.debugPipelineHeader
        strings.debugRunText = Words.debugRunText
        strings.debugRunAudio = Words.debugRunAudio
        strings.debugRunAudioWithWake = Words.debugRunAudioWithWake
        strings.debugResponse = Words.debugResponse
        strings.debugSend = Words.debugSend
        strings.debugInputText = Words.debugInputText
        strings.debugRunAction = Words.debugRunAction
        strings.debugErrorStarting = Words.debugErrorStarting
        strings.debugAudioUnavailable = Words.debugAudioUnavailable
        strings.cloud = .app
        return strings
    }
}
