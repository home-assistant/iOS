import HADashboardUIKit
import SwiftUI

/// The developer tools' Assist tab, the sentences parser (`tools-assist`), drawn the way the app's
/// settings are: sentences, one a line, in the language chosen for them, and how Assist's own agent
/// understands each, without acting on them: the intent it matched with all it found, or that
/// nothing matched. The results stay until they are cleared, and can be shared as a file.
public struct DashboardAssistToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    /// The language chosen last, as the web keeps it; empty before one is chosen.
    @AppStorage("assist_debug_language") private var rememberedLanguage = ""
    @ObservedObject private var host: Host
    @State private var text: String
    @State private var languages: [String] = []
    @State private var log = ParsedSentenceLog()
    @State private var isParsing = false
    @State private var error: String?
    @State private var share: DashboardShareItem?
    private let parsesOnAppear: Bool

    /// - Parameters:
    ///   - sentences: what the editor holds on opening.
    ///   - parses: whether those are parsed on opening.
    public init(host: Host, sentences: String = "", parses: Bool = false) {
        self.host = host
        self._text = State(initialValue: sentences)
        self.parsesOnAppear = parses
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    private var language: String {
        ParsedSentence.language(
            remembered: rememberedLanguage,
            user: host.context.presenter.language.identifier,
            supported: languages
        )
    }

    public var body: some View {
        HAInsetList {
            inputSection
            if !log.isEmpty {
                Section {
                    Button(strings.assistDownload) {
                        download()
                    }
                    Button(strings.assistClear, role: .destructive) {
                        log.clear()
                    }
                }
            }
            ForEach(log.entries) { entry in
                section(of: entry.parsed)
            }
        }
        .navigationTitle(strings.assistTitle)
        .navigationBarTitleDisplayMode(.inline)
        .dashboardShareSheet(item: $share)
        .task {
            await loadLanguages()
            if parsesOnAppear {
                await parse()
            }
        }
    }

    // MARK: Sections

    private var inputSection: some View {
        Section {
            if !languages.isEmpty {
                Picker(strings.assistLanguage, selection: Binding(
                    get: { language },
                    set: { rememberedLanguage = $0 }
                )) {
                    ForEach(languageOptions, id: \.code) { option in
                        Text(option.name).tag(option.code)
                    }
                }
            }
            TextEditor(text: $text)
                .autocorrectionDisabled()
                .frame(minHeight: 100)
            Button {
                Task {
                    await parse()
                }
            } label: {
                HStack {
                    Text(strings.assistParse)
                    if isParsing {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(ParsedSentence.sentences(in: text).isEmpty || isParsing)
        } header: {
            Text(strings.assistSentences)
        } footer: {
            if let error {
                Text(error)
                    .foregroundStyle(Color.haErrorColor)
            } else {
                Text(strings.assistDescription)
            }
        }
    }

    private func section(of parsed: ParsedSentence) -> some View {
        Section {
            LabeledContent(strings.assistLanguage, value: "\(name(of: parsed.language)) (\(parsed.language))")
            if let result = parsed.result {
                if let intent = parsed.intent {
                    LabeledContent(strings.assistIntent, value: intent)
                }
                Text(result.displayText)
                    .haFont(.footnote.monospaced())
                    .textSelection(.enabled)
            } else {
                Text(strings.assistNoMatch)
                    .haTextStyle(.secondary)
            }
        } header: {
            Label {
                Text(parsed.sentence)
                    .textCase(nil)
            } icon: {
                Image(systemSymbol: parsed.result == nil ? .xmarkCircleFill : .checkmarkCircleFill)
                    .foregroundStyle(parsed.result == nil ? Color.haErrorColor : Color.haSuccessColor)
            }
        }
    }

    // MARK: Languages

    private var languageOptions: [(code: String, name: String)] {
        // The one in use is offered even when the agent no longer lists it.
        Set(languages + [language]).map { (code: $0, name: name(of: $0)) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private func name(of language: String) -> String {
        locale.localizedString(forIdentifier: language.replacingOccurrences(of: "-", with: "_")) ?? language
    }

    /// The languages Home Assistant's own agent speaks. Without a list of them there is no choice,
    /// as on the web.
    private func loadLanguages() async {
        guard let host = host as? any DashboardVoiceHost,
              case let .success(value) = await host.voice(.conversationAgents(language: nil, country: nil)),
              case let .list(languages) = ConversationAgent.list(from: value)
              .first(where: { $0.id == ConversationAgent.homeAssistantId })?.supportedLanguages else {
            return
        }
        self.languages = languages
    }

    // MARK: Actions

    /// `conversation/agent/homeassistant/debug`. The field is emptied for the next sentences.
    private func parse() async {
        let sentences = ParsedSentence.sentences(in: text)
        guard !sentences.isEmpty else {
            return
        }
        isParsing = true
        defer { isParsing = false }
        let language = language
        switch await host.system(.parseSentences(sentences, language: language)) {
        case let .success(value):
            error = nil
            log.add(ParsedSentence.results(sentences: sentences, language: language, value: value))
            text = ""
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }

    private func download() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("intent_results.json")
        if let json = log.json, (try? json.write(to: url, atomically: true, encoding: .utf8)) != nil {
            share = DashboardShareItem(items: [url])
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAssistToolPage(
            host: DashboardVoicePreviewHost(),
            sentences: "Turn on the ceiling light",
            parses: true
        )
    }
}
