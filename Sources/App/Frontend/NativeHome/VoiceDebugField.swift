import Foundation
import Shared

/// The fields of a stage of a pipeline's run that the debug page labels, each by its key in the run's
/// events (the frontend's `debug.stages.*`). A field that is none of these is shown by its key.
enum VoiceDebugField: String, CaseIterable {
    case engine
    case input
    case intentInput = "intent_input"
    case textToSpeechInput = "tts_input"
    case language
    case model
    case output
    case pipeline
    case prefersLocal = "prefer_local"
    case processedLocally = "processed_locally"
    case responseType = "response_type"
    case timestamp
    case voice

    /// What the field is called, in the user's language. What is said to a stage is its input,
    /// whichever stage it is.
    var label: String {
        switch self {
        case .engine: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesEngine
        case .input, .intentInput, .textToSpeechInput: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesInput
        case .language: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesLanguage
        case .model: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesModel
        case .output: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesOutput
        case .pipeline: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesPipeline
        case .prefersLocal: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesPreferLocal
        case .processedLocally: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesProcessedLocally
        case .responseType: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesResponseType
        case .timestamp: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesTimestamp
        case .voice: FrontendStrings.uiPanelConfigVoiceAssistantsDebugStagesVoice
        }
    }
}
