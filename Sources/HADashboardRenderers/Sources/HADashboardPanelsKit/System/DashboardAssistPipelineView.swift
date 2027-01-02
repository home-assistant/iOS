import HADashboardUIKit
import SwiftUI

/// What an Assist pipeline is made of (`assist-pipeline-detail`), pushed from the voice assistants
/// page: its language, conversation agent, speech-to-text and text-to-speech engines, and wake word
/// engine. It only shows them: they are changed on the server.
struct DashboardAssistPipelineView: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardVoiceStrings) private var voiceStrings
    @Environment(\.locale) private var locale
    @EnvironmentObject private var context: DashboardContext
    let pipeline: AssistPipelineSummary
    let isPreferred: Bool

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    var body: some View {
        HAInsetList {
            Section {
                LabeledContent(strings.voiceName, value: pipeline.name)
                if let language = pipeline.language {
                    LabeledContent(
                        strings.voiceLanguage,
                        value: locale.localizedString(forIdentifier: language) ?? language
                    )
                }
                if isPreferred {
                    Label(strings.voicePreferred, systemSymbol: .starFill)
                }
            }
            Section {
                LabeledContent(strings.voiceConversationAgent, value: engineName(pipeline.conversationEngine))
            } footer: {
                Text(strings.voiceConversationDescription)
            }
            Section {
                LabeledContent(strings.voiceSpeechToText, value: engineName(pipeline.speechToTextEngine))
                LabeledContent(strings.voiceTextToSpeech, value: engineName(pipeline.textToSpeechEngine))
                if let voice = pipeline.textToSpeechVoice {
                    LabeledContent(voiceStrings.voice, value: voice)
                }
                LabeledContent(strings.voiceWakeWord, value: engineName(pipeline.wakeWordEntity))
            }
        }
        .navigationTitle(pipeline.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// An engine by its entity's name, or its integration's for one named by its integration.
    private func engineName(_ engine: String?) -> String {
        guard let engine, !engine.isEmpty else {
            return "—"
        }
        if engine.contains(".") {
            return context.entityName(engine)
        }
        return context.presenter.integrationName(engine)
    }
}

#Preview {
    NavigationStack {
        DashboardAssistPipelineView(
            pipeline: AssistPipelineSummary(
                id: "a",
                name: "Home Assistant",
                language: "en",
                conversationEngine: "conversation.home_assistant"
            ),
            isPreferred: true
        )
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
