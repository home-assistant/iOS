import HADashboardUIKit
import SwiftUI

/// The developer tools' actions (`tools-action`), drawn the way the app's settings are: the action
/// with a control for each of its fields, or written in YAML, the parameters it takes, and what it
/// answered. What was being written, and how, is there again the next time the page opens.
public struct DashboardActionsToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @ObservedObject private var context: DashboardContext
    @State private var call: ServerActionCall
    /// What the YAML editor holds, which may not read.
    @State private var yaml: String
    @State private var isYAML: Bool
    @State private var actions: [ServerAction] = []
    @State private var version: String?
    @State private var isPicking = false
    @State private var isPerforming = false
    @State private var response: HADashboardValue?
    @State private var error: String?
    private let performs: Bool

    /// - Parameters:
    ///   - call: what is written on opening; what was last written when there is none.
    ///   - isYAML: whether it is written in YAML; as it last was when `nil`.
    ///   - performs: whether the action is performed on opening, for previews and tests.
    public init(host: Host, call: ServerActionCall? = nil, isYAML: Bool? = nil, performs: Bool = false) {
        self.host = host
        self.context = host.context
        self.performs = performs
        // What was typed may not read yet: it is there again as it was.
        let typed = call == nil ? UserDefaults.standard.string(forKey: Self.textKey(host)) : nil
        let call = call ?? UserDefaults.standard.string(forKey: Self.callKey(host))
            .flatMap(ServerActionCall.init(yaml:)) ?? ServerActionCall()
        self._call = State(initialValue: call)
        self._yaml = State(initialValue: typed ?? call.yaml)
        self._isYAML = State(
            initialValue: call.needsYAML || (isYAML ?? UserDefaults.standard.bool(forKey: Self.modeKey(host)))
        )
    }

    private static func callKey(_ host: Host) -> String {
        "nativeHome.actionsTool.\(host.storageKey)"
    }

    /// What the YAML editor held, when it did not read.
    private static func textKey(_ host: Host) -> String {
        "nativeHome.actionsToolText.\(host.storageKey)"
    }

    private static func modeKey(_ host: Host) -> String {
        "nativeHome.actionsToolYAML.\(host.storageKey)"
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    /// The action written, as the server describes it.
    private var selected: ServerAction? {
        actions.first { $0.id == call.action }
    }

    public var body: some View {
        HAInsetList {
            modeSection
            if isYAML {
                yamlSection
            } else {
                Section {
                    DashboardAutomationServiceForm(
                        host: host,
                        value: Binding(get: { call.value }, set: { write(ServerActionCall(value: $0)) }),
                        isReadOnly: false,
                        keepsResponse: false
                    )
                    .environmentObject(context)
                    // The section's rounded corners would cut into the last field's.
                    .padding(.bottom, style.isPlatform ? .zero : DesignSystem.Spaces.two)
                    .dashboardBoxedRow()
                    .listRowBackground(style.isPlatform ? nil : Color.clear)
                }
            }
            performSection
            if let response {
                DashboardActionResponseSection(response: response, template: call.template(settingTo: response))
            }
            if let selected {
                DashboardActionParametersSection(
                    action: selected,
                    words: context.automationWords,
                    isYAML: isYAML,
                    documentation: URL(string: DocumentationAddress.url(
                        version: version,
                        path: "/integrations/\(selected.domain)"
                    ))
                ) {
                    var filled = call
                    filled.fillExamples(of: selected)
                    rewrite(filled)
                }
                // Folded in one mode and unfolded in the other.
                .id(isYAML)
            }
        }
        .navigationTitle(strings.toolsActions)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isPicking) {
            DashboardActionPicker(actions: actions.map(translated)) { action in
                rewrite(ServerActionCall(value: ["action": .string(action.id), "data": [:]]))
                response = nil
                error = nil
                isPicking = false
            }
        }
        .onChange(of: call) { call in
            UserDefaults.standard.set(call.yaml, forKey: Self.callKey(host))
        }
        .onChange(of: yaml) { yaml in
            let isReadable = ServerActionCall(yaml: yaml) != nil
            UserDefaults.standard.set(isReadable ? nil : yaml, forKey: Self.textKey(host))
        }
        .onChange(of: isYAML) { isYAML in
            UserDefaults.standard.set(isYAML, forKey: Self.modeKey(host))
        }
        .task {
            await load()
        }
    }

    // MARK: Sections

    private var modeSection: some View {
        Section {
            Picker(strings.toolsActions, selection: Binding(get: { isYAML }, set: { newMode in
                isYAML = newMode
                yaml = call.yaml
                error = nil
            })) {
                Text(strings.actionsUIMode).tag(false)
                Text(strings.actionsYAMLMode).tag(true)
            }
            .pickerStyle(.segmented)
            .disabled(call.needsYAML)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        } footer: {
            Text(call.needsYAML ? strings.actionsNoTemplates : strings.actionsDescription)
        }
    }

    private var yamlSection: some View {
        Section {
            Button {
                isPicking = true
            } label: {
                LabeledContent(strings.actionsAction) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(selected.map(translated)?.name ?? (call.action.isEmpty ? "—" : call.action))
                        if selected != nil {
                            Text(call.action)
                                .haFont(.footnote.monospaced())
                        }
                    }
                }
            }
            .haTextTint()
            TextEditor(text: Binding(get: { yaml }, set: { text in
                yaml = text
                if let written = ServerActionCall(yaml: text) {
                    write(written)
                }
            }))
            .haFont(.footnote.monospaced())
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .frame(minHeight: 160)
            .haCodeEditorSurface()
            .accessibilityLabel(strings.actionsYAMLMode)
        }
    }

    private var performSection: some View {
        Section {
            Button {
                Task {
                    await perform()
                }
            } label: {
                HStack {
                    Text(strings.actionsPerform)
                    if isPerforming {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(isPerforming)
        } footer: {
            if let error {
                Text(error)
                    .foregroundStyle(Color.haErrorColor)
            }
        }
    }

    private func translated(_ action: ServerAction) -> ServerAction {
        context.automationWords.translated(action, domainName: context.presenter.integrationName)
    }

    // MARK: Actions

    /// Takes what was edited; another action is no longer what the error was about, and a template
    /// the controls cannot show is written in YAML.
    private func write(_ written: ServerActionCall) {
        if written.action != call.action {
            error = nil
        }
        call = written
        if written.needsYAML, !isYAML {
            yaml = written.yaml
            isYAML = true
        }
    }

    /// Takes what was not typed, so the YAML editor is written again.
    private func rewrite(_ written: ServerActionCall) {
        write(written)
        yaml = written.yaml
    }

    private func load() async {
        if case let .success(value) = await host.system(.actions) {
            actions = ServerAction.actions(in: value)
        }
        if performs {
            await perform()
        }
        await DashboardAutomationWordsLoader.load(from: host)
        if case let .success(configuration) = await host.system(.coreConfiguration) {
            version = configuration["version"]?.stringValue
        }
    }

    /// `execute_script` with what is written, asking for the answer of an action that gives one.
    private func perform() async {
        let action = selected
        let problem = isYAML && ServerActionCall(yaml: yaml) == nil ? .invalidYAML : call.problem(for: action)
        guard problem == nil, let parts = call.parts else {
            error = problem?.text(isYAML: isYAML, strings: strings)
            return
        }
        let id = call.action
        let returnsResponse = action?.returnsResponse == true
        error = nil
        isPerforming = true
        defer { isPerforming = false }
        let result = await host.system(.performAction(
            domain: parts.domain,
            service: parts.service,
            data: call.data,
            target: call.target,
            returnsResponse: returnsResponse
        ))
        switch result {
        case let .success(answer):
            let answered = returnsResponse ? answer["response"] ?? .null : .null
            response = answered.isNull ? nil : answered
        case let .failure(failure):
            error = [strings.actionsFailed(id), failure.message].compactMap { $0 }.joined(separator: " ")
        }
    }
}

#Preview {
    NavigationStack {
        DashboardActionsToolPage(host: DashboardPanelsPreviewHost(), call: ServerActionCall(), isYAML: false)
    }
}
