import HADashboardUIKit
import SwiftUI

/// The past runs of a pipeline (`assist-pipeline-debug`, `/config/voice-assistants/debug/<id>`):
/// the run to look at, chosen among the ones the server remembers or stepped through from newer to
/// older, drawn stage by stage, and read again while it is still going; the button in the bar
/// leads to running the pipeline.
public struct DashboardAssistDebugPage<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject private var host: Host
    @State private var runs: [PipelineRunListing]?
    @State private var runId: String?
    @State private var events: [PipelineRunEvent]?
    @State private var failure: (title: String, message: String?)?
    private let pipelineId: String

    public init(host: Host, pipelineId: String) {
        self.host = host
        self.pipelineId = pipelineId
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if let runs {
                    if runs.isEmpty {
                        HAEmptyStateView(icon: .bugIcon, description: strings.debugNoRuns)
                    } else {
                        picker(runs)
                    }
                } else if failure == nil {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                }
                if let events {
                    if let run = PipelineRun(events: events) {
                        DashboardPipelineRunView(host: host, run: run)
                    } else {
                        HAAlertView(
                            events.isEmpty ? strings.debugNoEvents : strings.debugErrorShowingRun,
                            alertType: events.isEmpty ? .warning : .error
                        )
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(strings.debugHeader)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                DashboardVoiceLink(host: host, address: VoiceRoute.debugRun(pipelineId: pipelineId).address) {
                    MaterialDesignIconsImage(icon: .microphoneMessageIcon, size: 24)
                        .accessibilityLabel(strings.debugStartRun)
                }
            }
        }
        .task {
            await loadRuns()
        }
        .task(id: runId) {
            await followEvents()
        }
        .alert(
            failure?.title ?? "",
            isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })
        ) {
            Button(strings.ok, role: .cancel) {}
        } message: {
            Text(failure?.message ?? "")
        }
    }

    private func picker(_ runs: [PipelineRunListing]) -> some View {
        HStack {
            Button {
                step(1, in: runs)
            } label: {
                MaterialDesignIconsImage(icon: .rayEndArrowIcon, size: 24)
            }
            .disabled(runs.last?.id == runId)
            .accessibilityLabel(strings.debugOlderRun)
            Spacer(minLength: DesignSystem.Spaces.one)
            Menu {
                ForEach(runs) { run in
                    Button(name(of: run)) {
                        runId = run.id
                    }
                }
            } label: {
                HStack(spacing: DesignSystem.Spaces.half) {
                    Text(runs.first { $0.id == runId }.map(name(of:)) ?? strings.debugRun)
                    Image(systemSymbol: .chevronDown)
                        .font(.footnote)
                }
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            Button {
                step(-1, in: runs)
            } label: {
                MaterialDesignIconsImage(icon: .rayStartArrowIcon, size: 24)
            }
            .disabled(runs.first?.id == runId)
            .accessibilityLabel(strings.debugNewerRun)
        }
    }

    private func name(of run: PipelineRunListing) -> String {
        run.timestamp.map(host.context.presenter.dateTimeWithSecondsText) ?? run.id
    }

    private func step(_ offset: Int, in runs: [PipelineRunListing]) {
        guard let index = runs.firstIndex(where: { $0.id == runId }), runs.indices.contains(index + offset) else {
            return
        }
        runId = runs[index + offset].id
    }

    private func loadRuns() async {
        switch await host.voice(.pipelineRuns(pipelineId: pipelineId)) {
        case let .success(value):
            let runs = PipelineRunListing.list(from: value)
            self.runs = runs
            if runId == nil || !runs.contains(where: { $0.id == runId }) {
                runId = runs.first?.id
            }
        case let .failure(error):
            failure = (strings.debugErrorRuns, error.message)
        }
    }

    /// Reads the events of the run chosen, again every two seconds while it has not ended.
    private func followEvents() async {
        guard let runId else {
            events = nil
            return
        }
        while !Task.isCancelled {
            let answer = await host.voice(.pipelineRun(pipelineId: pipelineId, runId: runId))
            // Another run was chosen meanwhile.
            guard !Task.isCancelled else {
                return
            }
            switch answer {
            case let .success(value):
                let events = PipelineRunEvent.list(from: value)
                self.events = events
                if events.isEmpty || events.last?.endsRun == true {
                    return
                }
            case let .failure(error):
                failure = (strings.debugErrorEvents, error.message)
                return
            }
            try? await Task.sleep(for: .seconds(2))
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAssistDebugPage(
            host: DashboardVoicePreviewHost(),
            pipelineId: DashboardVoicePreviewFixtures.homeAssistantId
        )
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
