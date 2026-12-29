import Foundation

/// The fields an Assist pipeline is made and changed with, each by its name on the server
/// (`assist_pipeline/pipeline/create` and `update`). The frontend sends every one of them each
/// time, `null` for what the pipeline does without, and so does ``VoiceAppIntent``: a pipeline is
/// written whole.
public enum AssistPipelineField: String, CaseIterable, Sendable {
    case name
    case language
    case conversationEngine = "conversation_engine"
    case conversationLanguage = "conversation_language"
    case prefersLocalIntents = "prefer_local_intents"
    case speechToTextEngine = "stt_engine"
    case speechToTextLanguage = "stt_language"
    case textToSpeechEngine = "tts_engine"
    case textToSpeechLanguage = "tts_language"
    case textToSpeechVoice = "tts_voice"
    case wakeWordEntity = "wake_word_entity"
    case wakeWordId = "wake_word_id"

    /// What names the pipeline a change, a deletion or a preference is of.
    public static let pipelineId = "pipeline_id"

    /// Every field's name: what a new pipeline is sent with.
    public static let names = Set(allCases.map(\.rawValue))
}
