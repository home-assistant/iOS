import HADashboardUIKit

/// The words of the voice assistants' pages, in English unless the host hands translations in
/// through ``SwiftUICore/EnvironmentValues/dashboardVoiceStrings``. A value with arguments is a
/// function of them.
///
/// The English is the frontend's (`src/translations/en.json`), key by key, under
/// `ui.panel.config.voice_assistants` unless said otherwise.
/// Held by reference, as the pages' other words are: a view that reads them from the environment
/// then carries a pointer rather than every word, which on a phone's main thread is the difference
/// between a form that opens and a stack that overflows.
public final class DashboardVoiceStrings {
    public init() {}

    /// The words of Home Assistant Cloud's pages.
    public var cloud = DashboardCloudStrings()

    // MARK: Shared

    /// `ui.panel.config.dashboard.voice_assistants.main`
    public var title = "Voice assistants"
    /// `ui.common.cancel`
    public var cancel = "Cancel"
    /// `ui.common.delete`
    public var delete = "Delete"
    /// `ui.common.duplicate`
    public var duplicate = "Duplicate"
    /// `ui.common.clear`
    public var clear = "Clear"
    /// `ui.common.close`
    public var close = "Close"
    /// `ui.common.menu`
    public var menu = "Menu"
    /// `ui.dialogs.generic.ok`
    public var ok = "OK"
    /// `ui.components.data-table.search`
    public var search = "Search"
    /// What is said when the server answered with an error and no message.
    public var failed = "Something went wrong. Try again."
    /// `voiceAssistants[…].name` (`src/data/expose.ts`): products' names, not translated.
    public var assistantName: (VoiceAssistant) -> String = { assistant in
        switch assistant {
        case .assist: "Assist"
        case .alexa: "Amazon Alexa"
        case .googleAssistant: "Google Home"
        case .unknown: assistant.rawValue
        }
    }

    // MARK: Assistants (`assist-pref`)

    /// `assistants.caption`
    public var assistants = "Assistants"
    /// `ui.panel.config.cloud.account.remote.link_learn_how_it_works`
    public var learnHowItWorks = "Learn how it works"
    /// `assistants.pipeline.add_assistant`
    public var addAssistant = "Add assistant"
    /// `ui.panel.config.cloud.account.google.exposed_entities`
    public var exposedEntities: (Int) -> String = { $0 == 1 ? "\($0) entity exposed" : "\($0) entities exposed" }
    /// `assistants.pipeline.assist_devices`
    public var assistDevicesCount: (Int) -> String = { $0 == 1 ? "\($0) Assist device" : "\($0) Assist devices" }
    /// `assistants.pipeline.start_conversation`
    public var startConversation = "Start conversation"
    /// `assistants.pipeline.detail.set_as_preferred`
    public var setAsPreferred = "Set as preferred"
    /// `assistants.pipeline.detail.debug`
    public var debug = "Debug"
    /// `assistants.pipeline.delete.confirm_title`
    public var deleteConfirmTitle: (_ name: String) -> String = { "Delete \($0)?" }
    /// `assistants.pipeline.delete.confirm_text`
    public var deleteConfirmText: (_ name: String) -> String = { "\($0) will be permanently deleted." }
    /// `assistants.pipeline.delete.error_preferred`
    public var deleteErrorPreferred = "You cannot delete the preferred assistant"
    /// `assistants.pipeline.duplicate.name`
    public var duplicateName: (_ name: String) -> String = { "\($0) (Copy)" }
    /// `expose.expose_new_entities`
    public var exposeNewEntities = "Expose new entities"
    /// `expose.expose_new_entities_info`
    public var exposeNewEntitiesInfo = "Should new entities be exposed? Exposes supported devices that are not "
        + "classified as security devices."
    /// What the star beside the preferred assistant is read as (`ui.components.pipeline-picker.preferred`,
    /// without the assistant's name).
    public var preferred = "Preferred assistant"
    /// `ui.components.pipeline-picker.preferred`
    public var preferredAssistant: (_ name: String) -> String = { "Preferred assistant (\($0))" }
    /// `ui.components.pipeline-picker.pipeline`
    public var assistant = "Assistant"

    // MARK: Cloud, for someone not signed in (`cloud-discover`, `assistants.cloud`)

    /// `assistants.cloud.title`, with "Home Assistant Link" where the frontend puts its name.
    public var discoverTitle = "Get the best assistant with Home Assistant Link"
    /// `assistants.cloud.features.assistants.title`
    public var discoverAssistantsTitle = "Google Home and Amazon Alexa"
    /// `assistants.cloud.features.assistants.text`
    public var discoverAssistantsText = "Control all your Home Assistant devices via any Google Home-enabled or "
        + "Alexa-enabled device."
    /// `assistants.cloud.features.speech.title`
    public var discoverSpeechTitle = "Amazing speech options for Assist"
    /// `assistants.cloud.features.speech.text`
    public var discoverSpeechText = "Bring personality to your home by having it speak to you using our "
        + "neural-network-powered speech-to-text and text-to-speech services."
    /// `assistants.cloud.features.remote_access.title`
    public var discoverRemoteTitle = "Remote access"
    /// `assistants.cloud.features.remote_access.text`
    public var discoverRemoteText = "Secure remote access to your system while supporting the development of "
        + "Home Assistant."
    /// `assistants.cloud.and_more`
    public var discoverAndMore = "And more"
    /// `assistants.cloud.try_one_month`
    public var discoverTry = "Try 1 month for free"
    /// `assistants.cloud.sign_in`
    public var discoverSignIn = "Sign in"

    // MARK: A pipeline (`dialog-voice-assistant-pipeline-detail`, `assistants.pipeline.detail`)

    /// `detail.add_assistant_title`
    public var addAssistantTitle = "Add assistant"
    /// `detail.add_assistant_action`
    public var create = "Create"
    /// `detail.update_assistant_action`
    public var update = "Update"
    /// `detail.try_tts`
    public var tryVoice = "Try voice"
    /// `detail.add_streaming_wake_word`
    public var addStreamingWakeWord = "Add streaming wake word"
    /// `detail.form.name`
    public var name = "Name"
    /// `detail.form.language`
    public var language = "Language"
    /// `detail.form.conversation_engine`
    public var conversationAgent = "Conversation agent"
    /// `detail.form.prefer_local_intents`
    public var preferLocalIntents = "Prefer handling commands locally"
    /// `detail.form.prefer_local_intents_description`
    public var preferLocalIntentsDescription = "A command will first be sent to the local conversation agent. If "
        + "the local agent does not handle the command, it will be sent to selected agent."
    /// `detail.form.stt_engine`
    public var speechToText = "Speech-to-text"
    /// `detail.form.tts_engine`
    public var textToSpeech = "Text-to-speech"
    /// `detail.form.tts_voice`
    public var voice = "Voice"
    /// `detail.form.wake_word_entity`
    public var wakeWordEngine = "Wake word engine"
    /// `detail.form.wake_word_id`
    public var wakeWord = "Wake word"
    /// `ui.components.stt-picker.none` and its siblings.
    public var none = "None"
    /// `detail.steps.config.title`
    public var stepConfigTitle = "Configuration"
    /// `detail.steps.config.description`
    public var stepConfigDescription = "Give your assistant a name and select your language. Depending on this "
        + "language, you may be able to choose region-specific variants below."
    /// `detail.steps.conversation.description`
    public var stepConversationDescription = "The conversation agent is the brains of your assistant and will "
        + "process the incoming text commands."
    /// `detail.steps.stt.description`
    public var stepSpeechToTextDescription = "When you are controlling your assistant with voice, the "
        + "speech-to-text engine turns your voice command into text."
    /// `detail.steps.tts.description`
    public var stepTextToSpeechDescription = "When you are controlling your assistant with voice, the "
        + "text-to-speech engine turns the conversation text responses into audio."
    /// `detail.steps.wakeword.title`
    public var stepWakeWordTitle = "Streaming wake word engine"
    /// `detail.steps.wakeword.description`
    public var stepWakeWordDescription = "If a device supports streaming wake word engines, you can activate "
        + "Assist by saying this word."
    /// `detail.steps.wakeword.note`
    public var stepWakeWordNote = "Most recent devices support on-device wake word engines and are configured on "
        + "their device page."
    /// `detail.no_cloud_message`
    public var noCloudMessage = "You should have an active Home Assistant Link subscription to use its speech "
        + "services."
    /// `detail.no_cloud_action`
    public var noCloudAction = "Subscribe"
    /// What the dialog says when the server refused with no message (`_updatePipeline`).
    public var unknownError = "Unknown error"

    // MARK: Trying a voice (`dialog-tts-try`, `ui.dialogs.tts-try`)

    /// `header`
    public var tryHeader = "Try text-to-speech"
    /// `message`
    public var tryMessage = "Message"
    /// `message_example`
    public var tryMessageExample = "Hello. How can I assist?"
    /// `message_placeholder`
    public var tryMessagePlaceholder = "Enter a sentence to speak."
    /// `play`
    public var tryPlay = "Play"
    /// What the dialog says when the audio could not be made, before the server's words.
    public var tryUnableToLoad = "Unable to load example."
    /// What the dialog says when the audio could not be played.
    public var tryErrorPlaying = "Error playing audio."

    // MARK: Assist devices (`assistants.pipeline.devices`)

    /// `devices.title`
    public var devicesTitle = "Assist devices"
    /// `devices.device`
    public var devicesDevice = "Device"
    /// `devices.area`
    public var devicesArea = "Area"

    // MARK: Exposed entities (`ha-config-voice-assistants-expose`, `expose`)

    /// `expose.caption`
    public var expose = "Expose"
    /// `expose.unexpose`
    public var unexpose = "Unexpose"
    /// `expose.add`
    public var exposeEntities = "Expose entities"
    /// `expose.headers.aliases`
    public var aliases = "Aliases"
    /// `expose.aliases`
    public var aliasesCount: (Int) -> String = { "\($0) aliases" }
    /// `ui.common.remove`
    public var remove = "Remove"
    /// `ui.panel.config.entities.picker.search`
    public var searchEntities: (Int) -> String = { $0 == 1 ? "Search \($0) entity" : "Search \($0) entities" }
    /// `expose.expose_confirm_title`
    public var exposeConfirmTitle = "Expose selected entities?"
    /// `expose.expose_confirm_text`
    public var exposeConfirmText: (_ entities: Int, _ assistants: String) -> String = {
        "Do you want to expose \($0) entities to \($1)?"
    }

    /// `expose.unexpose_confirm_title`
    public var unexposeConfirmTitle = "Stop exposing selected entities?"
    /// `expose.unexpose_confirm_text`
    public var unexposeConfirmText: (_ entities: Int, _ assistants: String) -> String = {
        "Do you want to stop exposing \($0) entities to \($1)?"
    }

    /// `expose.manually_configured`
    public var manuallyConfigured = "Configured in YAML, not editable in UI"
    /// `expose.not_supported`
    public var notSupported = "Not supported by this assistant"
    /// `expose.expose_dialog.expose_to`
    public var exposeTo: (_ assistants: String) -> String = { "to \($0)" }
    /// `expose.expose_dialog.expose_entities`
    public var exposeCount: (Int) -> String = { $0 == 1 ? "Expose \($0) entity" : "Expose \($0) entities" }
    /// What the list says while nothing is exposed.
    public var noExposedEntities = "No entities exposed"
    /// What the list of the entities to expose says when nothing is left, or nothing is found.
    public var noEntities = "No entities"
    /// Selecting several rows, as the frontend's table does with its checkboxes
    /// (`ui.components.subpage-data-table.enter_selection_mode`).
    public var select = "Select"
    /// `ui.common.done`
    public var done = "Done"

    // MARK: Debugging a pipeline (`assist-pipeline-debug`, `assist-pipeline-run-debug`, `debug`)

    /// `debug.header`
    public var debugHeader = "Debug assistant"
    /// `debug.no_runs_found`
    public var debugNoRuns = "No runs found"
    /// `debug.older_run`
    public var debugOlderRun = "Older run"
    /// `debug.newer_run`
    public var debugNewerRun = "Newer run"
    /// `debug.start_debug_run`
    public var debugStartRun = "Start debug run"
    /// `debug.error.code`
    public var debugErrorCode = "Error code"
    /// `debug.error.fetch_events`
    public var debugErrorEvents = "Failed to fetch events"
    /// `debug.error.fetch_runs`
    public var debugErrorRuns = "Failed to fetch pipeline runs"
    /// `debug.error.playing_audio`
    public var debugErrorAudio = "Error playing audio"
    /// `debug.error.showing_run`
    public var debugErrorShowingRun = "Error showing run"
    /// `debug.error.title`
    public var debugErrorTitle = "Error"
    /// `debug.no_events`
    public var debugNoEvents = "There were no events in this run."
    /// `debug.play_audio`
    public var debugPlayAudio = "Play audio"
    /// `debug.stop_audio`
    public var debugStopAudio = "Stop audio"
    /// `debug.raw`
    public var debugRaw = "Raw"
    /// `debug.run`
    public var debugRun = "Run"
    /// `debug.stages.*`: the label of a field of a stage, by its key in the event.
    public var debugField: (_ key: String) -> String = { key in
        switch key {
        case "engine": "Engine"
        case "input", "intent_input", "tts_input": "Input"
        case "language": "Language"
        case "model": "Model"
        case "output": "Output"
        case "pipeline": "Pipeline"
        case "prefer_local": "Prefer handling locally"
        case "processed_locally": "Processed locally"
        case "response_type": "Response type"
        case "timestamp": "Timestamp"
        case "voice": "Voice"
        default: key
        }
    }

    /// `debug.stages.wake_word`, `speech_to_text`, `natural_language_processing`, `text_to_speech`:
    /// a stage's heading.
    public var debugStage: (PipelineRunStage) -> String = { stage in
        switch stage {
        case .wakeWord: "Wake word"
        case .speechToText: "Speech-to-text"
        case .intent: "Natural language processing"
        case .textToSpeech: "Text-to-speech"
        default: stage.rawValue
        }
    }

    /// How long a stage took, as the frontend writes it: "0.02s".
    public var debugSeconds: (_ seconds: String) -> String = { "\($0)s" }
    /// `debug.pipeline.header`
    public var debugPipelineHeader = "Assist pipeline"
    /// `debug.pipeline.run_text_pipeline`
    public var debugRunText = "Run text pipeline"
    /// `debug.pipeline.run_audio_pipeline`
    public var debugRunAudio = "Run audio pipeline"
    /// `debug.pipeline.run_audio_with_wake`
    public var debugRunAudioWithWake = "Run audio pipeline with wake word detection"
    /// `debug.pipeline.response`
    public var debugResponse = "Response"
    /// `debug.pipeline.send`
    public var debugSend = "Send"
    /// `debug.pipeline.input_text`
    public var debugInputText = "Input text"
    /// `debug.pipeline.run`
    public var debugRunAction = "Run"
    /// `debug.pipeline.error_starting`
    public var debugErrorStarting = "Error starting pipeline"
    /// Under the buttons that run a pipeline from audio: the microphone is the app's own Assist's.
    public var debugAudioUnavailable = "Running a pipeline from audio is done from Assist."
}
