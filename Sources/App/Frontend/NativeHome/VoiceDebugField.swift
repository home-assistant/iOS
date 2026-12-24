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
        case .engine: L10n.NativeHome.Voice.DebugField.engine
        case .input, .intentInput, .textToSpeechInput: L10n.NativeHome.Voice.DebugField.input
        case .language: L10n.NativeHome.Voice.DebugField.language
        case .model: L10n.NativeHome.Voice.DebugField.model
        case .output: L10n.NativeHome.Voice.DebugField.output
        case .pipeline: L10n.NativeHome.Voice.DebugField.pipeline
        case .prefersLocal: L10n.NativeHome.Voice.DebugField.preferLocal
        case .processedLocally: L10n.NativeHome.Voice.DebugField.processedLocally
        case .responseType: L10n.NativeHome.Voice.DebugField.responseType
        case .timestamp: L10n.NativeHome.Voice.DebugField.timestamp
        case .voice: L10n.NativeHome.Voice.DebugField.voice
        }
    }
}
