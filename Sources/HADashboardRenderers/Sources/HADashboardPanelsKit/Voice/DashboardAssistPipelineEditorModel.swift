import HADashboardUIKit
import SwiftUI

/// A pipeline being made or changed (`dialog-voice-assistant-pipeline-detail`): what its fields
/// can be set to, read from the server as the language and the engines change, with the rules of
/// ``AssistPipelineDraft`` applied as the frontend's pickers apply them.
@MainActor
final class DashboardAssistPipelineEditorModel: ObservableObject {
    typealias Ask = (VoiceServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    @Published private(set) var draft: AssistPipelineDraft
    /// The languages a pipeline can be in; `nil` until read, and the field is then left out.
    @Published private(set) var languages: [String]?
    @Published private(set) var agents: [ConversationAgent] = []
    @Published private(set) var speechToTextEngines: [SpeechEngine] = []
    @Published private(set) var textToSpeechEngines: [SpeechEngine] = []
    /// The voices of the chosen engine in its language; `nil` when there are none to choose.
    @Published private(set) var voices: [TextToSpeechVoice]?
    @Published private(set) var wakeWords: [WakeWord] = []
    @Published var showsWakeWord: Bool
    @Published private(set) var isLoaded = false
    @Published private(set) var isSaving = false
    @Published private(set) var error: String?

    /// The pipeline that is changed; `nil` for one that is made.
    let pipelineId: String?
    private var saved: AssistPipelineDraft
    private var country: String?
    private let ask: Ask

    init(pipelineId: String?, draft: AssistPipelineDraft, ask: @escaping Ask) {
        self.pipelineId = pipelineId
        self.draft = draft
        self.saved = draft
        // The wake word of a pipeline that has one is shown; else it is added from the menu.
        self.showsWakeWord = pipelineId != nil && draft.wakeWordEntity != nil
        self.ask = ask
    }

    /// Whether something changed since the editor opened or last saved (`isDirtyState`).
    var isDirty: Bool {
        draft != saved
    }

    /// A new pipeline can be made as soon as it has what the server requires; an existing one is
    /// sent once something of it changed.
    var canSave: Bool {
        (pipelineId == nil || isDirty) && draft.canBeSaved && !isSaving
    }

    var selectedAgent: ConversationAgent? {
        agents.first { $0.id == draft.conversationEngine }
    }

    /// The languages the conversation's language is chosen among; empty for an agent that takes
    /// every one, and the field is then left out.
    var conversationLanguages: [String] {
        if case let .list(languages) = selectedAgent?.supportedLanguages {
            return languages
        }
        return []
    }

    var speechToTextLanguages: [String] {
        speechToTextEngines.first { $0.id == draft.speechToTextEngine }?.supportedLanguages ?? []
    }

    var textToSpeechLanguages: [String] {
        textToSpeechEngines.first { $0.id == draft.textToSpeechEngine }?.supportedLanguages ?? []
    }

    /// Reads what the fields offer.
    func begin(country: String?) async {
        self.country = country
        if case let .success(value) = await ask(.pipelineLanguages) {
            languages = value["languages"]?.arrayValue?.compactMap(\.stringValue)
        }
        await reloadEngines()
        if draft.wakeWordEntity != nil {
            await reloadWakeWords()
        }
        // What the pickers filled in on opening is where the pipeline starts from, not a change.
        saved = draft
        isLoaded = true
    }

    func setName(_ name: String) {
        draft.name = name
        error = nil
    }

    func setLanguage(_ language: String) async {
        guard language != draft.language else {
            return
        }
        draft.language = language
        error = nil
        await reloadEngines()
    }

    func setAgent(_ id: String) {
        draft.conversationEngine = id
        draft.apply(agents: agents)
        error = nil
    }

    func setConversationLanguage(_ language: String) {
        draft.conversationLanguage = language
        error = nil
    }

    func setPrefersLocalIntents(_ value: Bool) {
        draft.prefersLocalIntents = value
        error = nil
    }

    func setSpeechToTextEngine(_ id: String?) {
        draft.speechToTextEngine = id
        draft.apply(speechToTextEngines: speechToTextEngines)
        error = nil
    }

    func setSpeechToTextLanguage(_ language: String) {
        draft.speechToTextLanguage = language
        error = nil
    }

    func setTextToSpeechEngine(_ id: String?) async {
        draft.textToSpeechEngine = id
        draft.apply(textToSpeechEngines: textToSpeechEngines)
        error = nil
        await reloadVoices()
    }

    func setTextToSpeechLanguage(_ language: String) async {
        draft.textToSpeechLanguage = language
        error = nil
        await reloadVoices()
    }

    func setVoice(_ id: String?) {
        draft.textToSpeechVoice = id
        error = nil
    }

    func setWakeWordEntity(_ entityId: String?) async {
        draft.setWakeWordEntity(entityId)
        error = nil
        await reloadWakeWords()
    }

    func setWakeWord(_ id: String) {
        draft.wakeWordId = id
        error = nil
    }

    /// Makes the pipeline, or changes it. Whether the server took it; what it said when not is
    /// kept in ``error``.
    func save() async -> Bool {
        isSaving = true
        defer { isSaving = false }
        let request: VoiceServerRequest = pipelineId.map { .updatePipeline(id: $0, draft) } ?? .createPipeline(draft)
        switch await ask(request) {
        case .success:
            saved = draft
            return true
        case let .failure(failure):
            error = failure.message ?? ""
            return false
        }
    }

    private func reloadEngines() async {
        let chosen = draft.language
        let language = chosen.isEmpty ? nil : chosen
        let agentsAnswer = await ask(.conversationAgents(language: language, country: country))
        // Another language was chosen meanwhile, and its engines are being read.
        guard draft.language == chosen else {
            return
        }
        if case let .success(value) = agentsAnswer {
            agents = ConversationAgent.list(from: value)
            draft.apply(agents: agents)
        }
        let speechToTextAnswer = await ask(.speechToTextEngines(language: language, country: country))
        guard draft.language == chosen else {
            return
        }
        if case let .success(value) = speechToTextAnswer {
            speechToTextEngines = SpeechEngine.list(from: value)
            draft.apply(speechToTextEngines: speechToTextEngines)
        }
        let textToSpeechAnswer = await ask(.textToSpeechEngines(language: language, country: country))
        guard draft.language == chosen else {
            return
        }
        if case let .success(value) = textToSpeechAnswer {
            textToSpeechEngines = SpeechEngine.list(from: value)
            draft.apply(textToSpeechEngines: textToSpeechEngines)
        }
        await reloadVoices()
    }

    private func reloadVoices() async {
        guard let engine = draft.textToSpeechEngine, let language = draft.textToSpeechLanguage else {
            voices = nil
            return
        }
        guard case let .success(value) = await ask(.textToSpeechVoices(engineId: engine, language: language)),
              draft.textToSpeechEngine == engine, draft.textToSpeechLanguage == language else {
            return
        }
        voices = TextToSpeechVoice.list(from: value)
        draft.apply(voices: voices)
    }

    private func reloadWakeWords() async {
        wakeWords = []
        guard let entityId = draft.wakeWordEntity else {
            return
        }
        guard case let .success(value) = await ask(.wakeWords(entityId: entityId)),
              draft.wakeWordEntity == entityId else {
            return
        }
        wakeWords = WakeWord.list(from: value)
        draft.apply(wakeWords: wakeWords)
    }
}
