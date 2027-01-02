import HADashboardUIKit
import SwiftUI

/// Makes or changes an Assist pipeline (`dialog-voice-assistant-pipeline-detail` and its
/// `assist-pipeline-detail-*` sections), in a sheet under the system's bar: its name and language,
/// the conversation agent, speech-to-text, text-to-speech with its voice and a way to try it, and
/// the streaming wake word, added from the menu as in the frontend.
struct DashboardAssistPipelineEditor<Host: DashboardVoiceHost>: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.haRadii) private var radii
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardAssistPipelineEditorModel
    @State private var isTryingVoice = false
    private let title: String?
    private let hasCloudSubscription: Bool
    private let onSave: () -> Void

    /// - Parameters:
    ///   - hasCloudSubscription: whether Cloud's speech services can be used; a new pipeline then
    ///     starts with them.
    ///   - onSave: called once the server took the pipeline.
    init(host: Host, edit: DashboardAssistPipelineEdit, hasCloudSubscription: Bool, onSave: @escaping () -> Void) {
        self.host = host
        self.title = edit.pipelineId == nil ? nil : edit.draft?.name
        self.hasCloudSubscription = hasCloudSubscription
        self.onSave = onSave
        let draft = edit.draft ?? Self.newDraft(host: host, hasCloudSubscription: hasCloudSubscription)
        _model = StateObject(wrappedValue: DashboardAssistPipelineEditorModel(
            pipelineId: edit.pipelineId,
            draft: draft
        ) { request in
            await host.voice(request)
        })
    }

    /// A new pipeline as the dialog starts it: Cloud's speech engines when there is a subscription.
    private static func newDraft(host: Host, hasCloudSubscription: Bool) -> AssistPipelineDraft {
        func cloudEngine(_ domain: String) -> String? {
            guard hasCloudSubscription else {
                return nil
            }
            return host.context.hass.entities.values
                .first { $0.platform == "cloud" && $0.entityId.hasPrefix("\(domain).") }?.entityId
        }
        return .new(
            serverLanguage: nil,
            userLanguage: host.context.presenter.language.language.languageCode?.identifier ?? "en",
            cloudSpeechToText: cloudEngine("stt"),
            cloudTextToSpeech: cloudEngine("tts")
        )
    }

    var body: some View {
        HAFormPage {
            Group {
                if let error = model.error {
                    Section {
                        HAAlertView(error.isEmpty ? strings.unknownError : error, alertType: .error)
                    }
                }
                section(strings.stepConfigTitle, strings.stepConfigDescription) {
                    HAInput(
                        label: strings.name,
                        text: Binding(get: { model.draft.name }, set: { model.setName($0) }),
                        isRequired: true
                    )
                    if let languages = model.languages {
                        languageSelect(strings.language, languages, sorted: true, selection: model.draft.language) {
                            language in Task { await model.setLanguage(language) }
                        }
                    }
                }
                conversationSection
                if !hasCloudSubscription, model.draft.usesCloudSpeech {
                    HAAlertView(alertType: .warning) {
                        Text(strings.noCloudMessage)
                    } action: {
                        Button(strings.noCloudAction) {
                            host.context.perform(.navigate(path: VoiceRoute.cloud(.start).address))
                        }
                        // Only the button itself: a row of a list is pressed anywhere for a button without a style.
                        .buttonStyle(.borderless)
                    }
                }
                speechToTextSection
                textToSpeechSection
                if model.showsWakeWord {
                    wakeWordSection
                }
            }
            .disabled(model.isSaving)
        }
        .navigationTitle(title ?? strings.addAssistantTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                DashboardDismissButton(isNew: model.pipelineId == nil, cancelTitle: strings.cancel)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(model.pipelineId == nil ? strings.create : strings.update) {
                    Task {
                        if await model.save() {
                            onSave()
                            dismiss()
                        }
                    }
                }
                .disabled(!model.canSave)
            }
            if !model.showsWakeWord, hasWakeWordEngines {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button(strings.addStreamingWakeWord) {
                            model.showsWakeWord = true
                        }
                    } label: {
                        Image(systemSymbol: .ellipsisCircle)
                    }
                    .accessibilityLabel(strings.menu)
                }
            }
        }
        .interactiveDismissDisabled(model.isDirty)
        .task {
            let configuration = await host.system(.coreConfiguration)
            let country = (try? configuration.get()).map(CoreConfiguration.init(value:))?.country
            await model.begin(country: country.flatMap { $0.isEmpty ? nil : $0 })
        }
        .sheet(isPresented: $isTryingVoice) {
            if let engine = model.draft.textToSpeechEngine {
                NavigationStack {
                    DashboardTextToSpeechTryPage(
                        host: host,
                        engine: engine,
                        language: model.draft.textToSpeechLanguage,
                        voice: model.draft.textToSpeechVoice
                    )
                }
                .modifier(host.surroundings())
            }
        }
    }

    private var conversationSection: some View {
        section(strings.conversationAgent, strings.stepConversationDescription) {
            HASelect(
                label: strings.conversationAgent,
                options: model.agents.map { HASelectOption(id: $0.id, title: $0.name) },
                selection: Binding(get: { model.draft.conversationEngine ?? "" }, set: { model.setAgent($0) })
            )
            if !model.conversationLanguages.isEmpty {
                languageSelect(
                    strings.language,
                    model.conversationLanguages,
                    sorted: false,
                    selection: model.draft.conversationLanguage ?? ""
                ) { model.setConversationLanguage($0) }
            }
            if model.draft.offersLocalIntents {
                HASwitchField(
                    label: strings.preferLocalIntents,
                    helper: strings.preferLocalIntentsDescription,
                    isOn: Binding(
                        get: { model.draft.prefersLocalIntents ?? true },
                        set: { model.setPrefersLocalIntents($0) }
                    )
                )
            }
        }
    }

    private var speechToTextSection: some View {
        section(strings.speechToText, strings.stepSpeechToTextDescription) {
            HASelect(
                label: strings.speechToText,
                options: engineOptions(model.speechToTextEngines, selected: model.draft.speechToTextEngine),
                selection: Binding(
                    get: { model.draft.speechToTextEngine ?? "" },
                    set: { model.setSpeechToTextEngine($0.isEmpty ? nil : $0) }
                )
            )
            if !model.speechToTextLanguages.isEmpty {
                languageSelect(
                    strings.language,
                    model.speechToTextLanguages,
                    sorted: false,
                    selection: model.draft.speechToTextLanguage ?? ""
                ) { model.setSpeechToTextLanguage($0) }
            }
        }
    }

    private var textToSpeechSection: some View {
        section(strings.textToSpeech, strings.stepTextToSpeechDescription) {
            HASelect(
                label: strings.textToSpeech,
                options: engineOptions(model.textToSpeechEngines, selected: model.draft.textToSpeechEngine),
                selection: Binding(
                    get: { model.draft.textToSpeechEngine ?? "" },
                    set: { engine in Task { await model.setTextToSpeechEngine(engine.isEmpty ? nil : engine) } }
                )
            )
            if !model.textToSpeechLanguages.isEmpty {
                languageSelect(
                    strings.language,
                    model.textToSpeechLanguages,
                    sorted: false,
                    selection: model.draft.textToSpeechLanguage ?? ""
                ) { language in Task { await model.setTextToSpeechLanguage(language) } }
            }
            if let voices = model.voices {
                HASelect(
                    label: strings.voice,
                    options: (model.draft.textToSpeechVoice == nil ? [HASelectOption(id: "", title: strings.none)] : [])
                        + voices.map { HASelectOption(id: $0.id, title: $0.name) },
                    selection: Binding(
                        get: { model.draft.textToSpeechVoice ?? "" },
                        set: { model.setVoice($0.isEmpty ? nil : $0) }
                    )
                )
            }
            if model.draft.textToSpeechEngine != nil {
                HAFormButton(strings.tryVoice) {
                    isTryingVoice = true
                }
            }
        }
    }

    private var wakeWordSection: some View {
        section(strings.stepWakeWordTitle, strings.stepWakeWordDescription) {
            HAAlertView(strings.stepWakeWordNote, alertType: .info)
            HAPickerField(
                label: strings.wakeWordEngine,
                value: model.draft.wakeWordEntity,
                items: wakeWordEngines.map { HAPickerItem(id: $0, primary: host.context.entityName($0), secondary: $0) }
            ) { entityId in
                Task { await model.setWakeWordEntity(entityId) }
            }
            if !model.wakeWords.isEmpty {
                HASelect(
                    label: strings.wakeWord,
                    options: model.wakeWords
                        .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
                        .map { HASelectOption(id: $0.id, title: $0.name) },
                    selection: Binding(get: { model.draft.wakeWordId ?? "" }, set: { model.setWakeWord($0) })
                )
            }
        }
    }

    private var wakeWordEngines: [String] {
        host.context.states.all.map(\.entityId).filter { $0.hasPrefix("wake_word.") }.sorted()
    }

    private var hasWakeWordEngines: Bool {
        !wakeWordEngines.isEmpty
    }

    /// An engine by its entity's name, or its own for one named by its integration; "None" first,
    /// as the engines are not required.
    private func engineOptions(_ engines: [SpeechEngine], selected: String?) -> [HASelectOption<String>] {
        [HASelectOption(id: "", title: strings.none)] + SpeechEngine.offered(engines, selected: selected)
            .map { engine in
                HASelectOption(
                    id: engine.id,
                    title: engine.isEntity ? host.context.entityName(engine.id) : engine.name ?? engine.id
                )
            }
    }

    private func languageSelect(
        _ label: String,
        _ languages: [String],
        sorted: Bool,
        selection: String,
        onChange: @escaping (String) -> Void
    ) -> some View {
        let options = languages.map { language in
            HASelectOption(
                id: language,
                title: locale.localizedString(forIdentifier: language.replacingOccurrences(of: "-", with: "_"))
                    ?? language
            )
        }
        return HASelect(
            label: label,
            options: sorted
                ? options.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
                : options,
            selection: Binding(get: { selection }, set: onChange)
        )
    }

    @ViewBuilder
    private func section(
        _ title: String,
        _ description: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        if style.isPlatform {
            Section {
                content()
            } header: {
                Text(title)
            } footer: {
                Text(description)
            }
        } else {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    Text(title)
                        .haFont(.system(size: 18, weight: .medium))
                    Text(description)
                        .haFont(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                content()
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay {
                RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf))
                    .strokeBorder(Color.haDivider, lineWidth: 1)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAssistPipelineEditor(
            host: DashboardVoicePreviewHost(),
            edit: DashboardAssistPipelineEdit(pipelineId: nil, draft: nil),
            hasCloudSubscription: false
        ) {}
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
