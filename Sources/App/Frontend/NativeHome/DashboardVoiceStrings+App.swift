import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Voice

extension DashboardVoiceStrings {
    /// The voice assistants' pages' words in the user's language, from the app's translations. The
    /// assistants' names are products' names, which are left as the kit has them.
    static var app: DashboardVoiceStrings {
        var strings = DashboardVoiceStrings()
        strings.title = FrontendStrings.uiPanelConfigDashboardVoiceAssistantsMain
        strings.cancel = FrontendStrings.uiCommonCancel
        strings.delete = FrontendStrings.uiCommonDelete
        strings.duplicate = FrontendStrings.uiCommonDuplicate
        strings.clear = FrontendStrings.uiCommonClear
        strings.close = FrontendStrings.uiCommonClose
        strings.menu = FrontendStrings.uiCommonMenu
        strings.ok = FrontendStrings.uiCommonOk
        strings.search = FrontendStrings.uiComponentsDataTableSearch
        strings.failed = Words.failed
        strings.assistants = FrontendStrings.uiPanelConfigGenericHeadersAssistants
        strings.learnHowItWorks = FrontendStrings.uiPanelConfigCloudAccountRemoteLinkLearnHowItWorks
        strings.addAssistant = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineAddAssistant
        strings.exposedEntities = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudAccountGoogleExposedEntities,
            ["number": $0]
        ) }
        strings.assistDevicesCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineAssistDevices,
            ["number": $0]
        ) }
        strings.startConversation = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineStartConversation
        strings.setAsPreferred = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailSetAsPreferred
        strings.debug = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailDebug
        strings.deleteConfirmTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDeleteConfirmTitle,
            ["name": $0]
        ) }
        strings.deleteConfirmText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDeleteConfirmText,
            ["name": $0]
        ) }
        strings.deleteErrorPreferred = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDeleteErrorPreferred
        strings.duplicateName = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigHelpersPickerDuplicateName,
            ["name": $0]
        ) }
        strings.exposeNewEntities = FrontendStrings.uiPanelConfigCloudAccountGoogleExposeNewEntities
        strings.exposeNewEntitiesInfo = FrontendStrings.uiPanelConfigVoiceAssistantsExposeExposeNewEntitiesInfo
        strings.preferred = Words.preferred
        strings.preferredAssistant = { FrontendStrings.format(
            FrontendStrings.uiComponentsPipelinePickerPreferred,
            ["preferred": $0]
        ) }
        strings.assistant = FrontendStrings.uiComponentsPipelinePickerPipeline
        strings.discoverTitle = Words.discoverTitle
        strings.discoverAssistantsTitle = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsCloudFeaturesAssistantsTitle
        strings.discoverAssistantsText = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsCloudFeaturesAssistantsText
        strings.discoverSpeechTitle = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsCloudFeaturesSpeechTitle
        strings.discoverSpeechText = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsCloudFeaturesSpeechText
        strings.discoverRemoteTitle = FrontendStrings.uiPanelConfigCloudAccountOnboardingRemoteTitle
        strings.discoverRemoteText = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsCloudFeaturesRemoteAccessText
        strings.discoverAndMore = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsCloudAndMore
        strings.discoverTry = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsCloudTryOneMonth
        strings.discoverSignIn = FrontendStrings.uiPanelConfigCloudLoginSignIn
        strings.addAssistantTitle = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailAddAssistantTitle
        strings.create = FrontendStrings.uiPanelConfigHelpersDialogCreate
        strings.update = FrontendStrings.uiCommonUpdate
        strings.tryVoice = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailTryTts
        strings.addStreamingWakeWord = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailAddStreamingWakeWord
        strings.name = FrontendStrings.uiPanelConfigVoiceAssistantsExposeHeadersName
        strings.language = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormLanguage
        strings.conversationAgent = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormConversationEngine
        strings.preferLocalIntents = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormPreferLocalIntents
        strings.preferLocalIntentsDescription = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormPreferLocalIntentsDescription
        strings.speechToText = FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesSpeechToText
        strings.textToSpeech = FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesTextToSpeech
        strings.voice = FrontendStrings.uiPanelConfigCloudAccountOverviewFeatureVoice
        strings.wakeWordEngine = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormWakeWordEntity
        strings.wakeWord = FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesWakeWord
        strings.none = FrontendStrings.uiCommonNone
        strings.stepConfigTitle = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsConfigTitle
        strings.stepConfigDescription = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsConfigDescription
        strings.stepConversationDescription = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsConversationDescription
        strings.stepSpeechToTextDescription = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsSttDescription
        strings.stepTextToSpeechDescription = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsTtsDescription
        strings.stepWakeWordTitle = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsWakewordTitle
        strings.stepWakeWordDescription = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsWakewordDescription
        strings.stepWakeWordNote = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsWakewordNote
        strings.noCloudMessage = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailNoCloudMessage
        strings.noCloudAction = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailNoCloudAction
        strings.unknownError = FrontendStrings.uiCommonUnknownError
        strings.tryHeader = FrontendStrings.uiPanelConfigCloudAccountTtsDialogHeader
        strings.tryMessage = FrontendStrings.uiPanelConfigCloudAccountTtsDialogMessage
        strings.tryMessageExample = FrontendStrings.uiDialogsTtsTryMessageExample
        strings.tryMessagePlaceholder = FrontendStrings.uiDialogsTtsTryMessagePlaceholder
        strings.tryPlay = FrontendStrings.uiPanelConfigCloudAccountTtsDialogPlay
        strings.tryUnableToLoad = FrontendStrings.format(
            FrontendStrings.uiPanelConfigCloudAccountTtsUnableLoadExample,
            ["error": ""]
        ).trimmingCharacters(in: .whitespaces)
        strings.tryErrorPlaying = FrontendStrings.uiPanelConfigCloudAccountTtsErrorPlayingAudio
        strings.devicesTitle = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDevicesTitle
        strings.devicesDevice = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDevicesDevice
        strings.devicesArea = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDevicesArea
        strings.expose = FrontendStrings.uiPanelConfigVoiceAssistantsExposeExpose
        strings.unexpose = FrontendStrings.uiPanelConfigVoiceAssistantsExposeUnexpose
        strings.exposeEntities = FrontendStrings.uiPanelConfigVoiceAssistantsExposeAdd
        strings.aliases = FrontendStrings.uiPanelConfigVoiceAssistantsExposeHeadersAliases
        strings.aliasesCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigVoiceAssistantsExposeAliases,
            ["count": $0]
        ) }
        strings.remove = FrontendStrings.uiCommonRemove
        strings.searchEntities = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigEntitiesPickerSearch,
            ["number": $0]
        ) }
        strings.exposeConfirmTitle = FrontendStrings.uiPanelConfigVoiceAssistantsExposeExposeConfirmTitle
        strings.exposeConfirmText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigVoiceAssistantsExposeExposeConfirmText,
            ["entities": $0, "assistants": $1]
        ) }
        strings.unexposeConfirmTitle = FrontendStrings.uiPanelConfigVoiceAssistantsExposeUnexposeConfirmTitle
        strings.unexposeConfirmText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigVoiceAssistantsExposeUnexposeConfirmText,
            ["entities": $0, "assistants": $1]
        ) }
        strings.manuallyConfigured = FrontendStrings.uiPanelConfigVoiceAssistantsExposeManuallyConfigured
        strings.notSupported = FrontendStrings.uiPanelConfigVoiceAssistantsExposeNotSupported
        strings.exposeTo = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigVoiceAssistantsExposeExposeDialogExposeTo,
            ["assistants": $0]
        ) }
        strings.exposeCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigVoiceAssistantsExposeExposeDialogExposeEntities,
            ["count": $0]
        ) }
        strings.noExposedEntities = Words.noExposedEntities
        strings.noEntities = FrontendStrings.uiPanelConfigZhaGroupsNoEntities
        strings.select = FrontendStrings.uiComponentsDateRangePickerSelect
        strings.done = FrontendStrings.uiPanelConfigCloudAccountOnboardingDone
        strings.debugHeader = FrontendStrings.uiPanelConfigVoiceAssistantsDebugHeader
        strings.debugNoRuns = FrontendStrings.uiPanelConfigVoiceAssistantsDebugNoRunsFound
        strings.debugOlderRun = FrontendStrings.uiPanelConfigVoiceAssistantsDebugOlderRun
        strings.debugNewerRun = FrontendStrings.uiPanelConfigVoiceAssistantsDebugNewerRun
        strings.debugStartRun = FrontendStrings.uiPanelConfigVoiceAssistantsDebugStartDebugRun
        strings.debugErrorCode = FrontendStrings.uiPanelConfigVoiceAssistantsDebugErrorCode
        strings.debugErrorEvents = FrontendStrings.uiPanelConfigVoiceAssistantsDebugErrorFetchEvents
        strings.debugErrorRuns = FrontendStrings.uiPanelConfigVoiceAssistantsDebugErrorFetchRuns
        strings.debugErrorAudio = FrontendStrings.uiPanelConfigVoiceAssistantsDebugErrorPlayingAudio
        strings.debugErrorShowingRun = FrontendStrings.uiPanelConfigVoiceAssistantsDebugErrorShowingRun
        strings.debugErrorTitle = FrontendStrings.uiPanelConfigCloudAccountOverviewError
        strings.debugNoEvents = FrontendStrings.uiPanelConfigVoiceAssistantsDebugNoEvents
        strings.debugPlayAudio = FrontendStrings.uiPanelConfigVoiceAssistantsDebugPlayAudio
        strings.debugStopAudio = FrontendStrings.uiPanelConfigVoiceAssistantsDebugStopAudio
        strings.debugRaw = FrontendStrings.uiPanelConfigVoiceAssistantsDebugRaw
        strings.debugRun = FrontendStrings.uiPanelConfigVoiceAssistantsDebugRun
        strings.debugField = { VoiceDebugField(rawValue: $0)?.label ?? $0 }
        strings.debugStage = { stage in
            switch stage {
            case .wakeWord: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesWakeWord
            case .speechToText: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesSpeechToText
            case .intent: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesNaturalLanguageProcessing
            case .textToSpeech: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesTextToSpeech
            default: stage.rawValue
            }
        }
        strings.debugSeconds = { Words.debugSeconds($0) }
        strings.debugPipelineHeader = FrontendStrings.uiPanelConfigVoiceAssistantsDebugPipelineHeader
        strings.debugRunText = FrontendStrings.uiPanelConfigVoiceAssistantsDebugPipelineRunTextPipeline
        strings.debugRunAudio = FrontendStrings.uiPanelConfigVoiceAssistantsDebugPipelineRunAudioPipeline
        strings.debugRunAudioWithWake = FrontendStrings.uiPanelConfigVoiceAssistantsDebugPipelineRunAudioWithWake
        strings.debugResponse = FrontendStrings.uiPanelConfigToolsTabsActionsResponse
        strings.debugSend = FrontendStrings.uiPanelConfigVoiceAssistantsDebugPipelineSend
        strings.debugInputText = FrontendStrings.uiPanelConfigVoiceAssistantsDebugPipelineInputText
        strings.debugRunAction = FrontendStrings.uiPanelConfigVoiceAssistantsDebugRun
        strings.debugErrorStarting = FrontendStrings.uiPanelConfigVoiceAssistantsDebugPipelineErrorStarting
        strings.debugAudioUnavailable = Words.debugAudioUnavailable
        strings.cloud = .app
        return strings
    }
}
