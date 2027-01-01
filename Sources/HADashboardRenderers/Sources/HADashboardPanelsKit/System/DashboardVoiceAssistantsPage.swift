import HADashboardUIKit
import SwiftUI

/// The voice assistants page of Home Assistant's settings (`ha-config-voice-assistants-assistants`),
/// drawn the way the app's settings are: the Assist pipelines, the preferred one first, each
/// pushing what it is made of, and how many entities each voice assistant is given, pushing the
/// list of them.
public struct DashboardVoiceAssistantsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<AssistPipelineList>.loading
    @State private var exposed: ExposedEntities?

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(pipelines):
                list(pipelines)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.voiceTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await load()
        }
    }

    private func list(_ pipelines: AssistPipelineList) -> some View {
        HAInsetList {
            Section("Assist") {
                ForEach(pipelines.pipelines) { pipeline in
                    NavigationLink {
                        DashboardAssistPipelineView(
                            pipeline: pipeline,
                            isPreferred: pipeline.id == pipelines.preferredId
                        )
                        .modifier(host.surroundings())
                    } label: {
                        pipelineRow(pipeline, isPreferred: pipeline.id == pipelines.preferredId)
                    }
                }
                Button(strings.voiceAddAssistant) {
                    host.presentUnavailable(strings.voiceAddAssistant)
                }
            }
            if let exposed {
                Section(strings.voiceExpose) {
                    ForEach([VoiceAssistant.assist, .alexa, .googleAssistant], id: \.self) { assistant in
                        let entityIds = exposed.entityIds(exposedTo: assistant)
                        if assistant == .assist || !entityIds.isEmpty {
                            NavigationLink {
                                DashboardExposedEntitiesPage(assistant: assistant, entityIds: entityIds)
                                    .modifier(host.surroundings())
                            } label: {
                                LabeledContent(assistant.name, value: strings.voiceExposedEntities(entityIds.count))
                            }
                        }
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func pipelineRow(_ pipeline: AssistPipelineSummary, isPreferred: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(pipeline.name)
                if let language = pipeline.language {
                    Text(locale.localizedString(forIdentifier: language) ?? language)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
            Spacer(minLength: 8)
            if isPreferred {
                MaterialDesignIconsImage(icon: .starIcon, size: 20)
                    .haTextStyle(.secondary)
                    .accessibilityLabel(strings.voicePreferred)
            }
        }
    }

    private func load() async {
        switch await host.system(.assistPipelines) {
        case let .success(value):
            state = .loaded(AssistPipelineList(value: value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
        if case let .success(value) = await host.system(.exposedEntities) {
            exposed = ExposedEntities(value: value)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardVoiceAssistantsPage(host: DashboardPanelsPreviewHost())
    }
}
