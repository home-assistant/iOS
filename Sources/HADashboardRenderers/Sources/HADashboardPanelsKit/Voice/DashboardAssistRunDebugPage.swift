import HADashboardUIKit
import SwiftUI

/// Runs a pipeline and shows how the run goes (`assist-pipeline-run-debug`,
/// `/config/voice-assistants/debug[?pipeline=<id>]`): the pipeline to run, a sentence to give it,
/// then each run stage by stage, the conversation going on with what is answered next. Running
/// from audio streams the microphone, which is the app's own Assist's: those buttons are disabled.
public struct DashboardAssistRunDebugPage<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject private var host: Host
    @State private var pipelines = VoiceAssistPipelines()
    @State private var pipelineId: String?
    /// The runs of the conversation, the newest first.
    @State private var runs: [PipelineRun] = []
    @State private var isFinished = true
    @State private var isAskingText = false
    @State private var text = ""
    @State private var failure: String?

    public init(host: Host, pipelineId: String? = nil) {
        self.host = host
        _pipelineId = State(initialValue: pipelineId)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if runs.isEmpty {
                    start
                } else {
                    HAInput(label: strings.debugResponse, text: $text, isDisabled: !isFinished)
                    Button(strings.debugSend) {
                        Task { await run(text) }
                    }
                    .buttonStyle(.primaryButton)
                    .disabled(!isFinished || text.isEmpty)
                }
                ForEach(Array(runs.enumerated()), id: \.offset) { _, run in
                    DashboardPipelineRunView(host: host, run: run)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .haFormGround()
        .navigationTitle(strings.debugPipelineHeader)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !runs.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    Button(strings.clear) {
                        runs = []
                        text = ""
                    }
                    .disabled(!isFinished)
                }
            }
        }
        .task {
            pipelines = await host.voice(.pipelines, VoiceAssistPipelines.init(value:)) ?? pipelines
        }
        .alert(strings.debugInputText, isPresented: $isAskingText) {
            TextField(strings.debugInputText, text: $text)
            Button(strings.debugRunAction) {
                Task { await run(text) }
            }
            Button(strings.cancel, role: .cancel) {}
        }
        .alert(
            strings.debugErrorStarting,
            isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })
        ) {
            Button(strings.ok, role: .cancel) {}
        } message: {
            Text(failure ?? "")
        }
    }

    @ViewBuilder private var start: some View {
        HASelect(
            label: strings.assistant,
            options: [HASelectOption(id: "", title: strings.preferredAssistant(preferredName))]
                + pipelines.pipelines.map { HASelectOption(id: $0.id, title: $0.name) },
            selection: Binding(get: { pipelineId ?? "" }, set: { pipelineId = $0.isEmpty ? nil : $0 })
        )
        Button(strings.debugRunText) {
            text = ""
            isAskingText = true
        }
        .buttonStyle(.primaryButton)
        Button(strings.debugRunAudio) {}
            .buttonStyle(.secondaryButton)
            .disabled(true)
        Button(strings.debugRunAudioWithWake) {}
            .buttonStyle(.secondaryButton)
            .disabled(true)
        HAInputHelperText(strings.debugAudioUnavailable)
    }

    private var preferredName: String {
        pipelines.pipeline(pipelines.preferredId)?.name ?? ""
    }

    /// Runs the pipeline on a sentence (`_runTextPipeline`), in the conversation the runs so far
    /// are part of.
    private func run(_ sentence: String) async {
        guard !sentence.isEmpty else {
            return
        }
        let options = PipelineRunOptions(
            text: sentence,
            pipelineId: pipelineId,
            conversationId: runs.first?.conversationId
        )
        isFinished = false
        text = ""
        var current: PipelineRun?
        for await value in host.voiceEvents(.runPipeline(options)) {
            guard let event = PipelineRunEvent(value: value) else {
                continue
            }
            if var updated = current {
                updated.process(event)
                current = updated
                if !runs.isEmpty {
                    runs[0] = updated
                }
            } else if let started = PipelineRun(start: event, options: options) {
                current = started
                runs.insert(started, at: 0)
            }
            if event.endsRun {
                break
            }
        }
        if current == nil {
            failure = strings.failed
        }
        isFinished = true
    }
}

#Preview {
    NavigationStack {
        DashboardAssistRunDebugPage(host: DashboardVoicePreviewHost())
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
