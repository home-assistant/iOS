import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The voice assistants' pages in their main states, as the snapshot tests draw them on the
/// fixture host, in a stack as the app pushes or presents them.
enum DashboardVoiceSnapshotPage: String, CaseIterable {
    case assistants
    case assistantsFailed
    case newAssistant
    case editAssistant
    case tryVoice
    case expose
    case exposeNothing
    case exposeEntities
    case debug
    case debugNoRuns
    case debugRun
    case assistDevices

    /// Taller than a phone for the pages that are longer than one, so the whole of them is drawn.
    var size: CGSize {
        switch self {
        case .assistants, .editAssistant, .debug: CGSize(width: 402, height: 1500)
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = Self.host(for: self)
        NavigationStack {
            switch self {
            case .assistants, .assistantsFailed:
                DashboardVoiceAssistantsScreen(host: host)
            case .newAssistant:
                DashboardAssistPipelineEditor(
                    host: host,
                    edit: DashboardAssistPipelineEdit(pipelineId: nil, draft: nil),
                    hasCloudSubscription: false
                ) {}
            case .editAssistant:
                DashboardAssistPipelineEditor(
                    host: host,
                    edit: DashboardAssistPipelineEdit(
                        pipelineId: DashboardVoicePreviewFixtures.localId,
                        draft: VoiceAssistPipelines(value: DashboardVoicePreviewFixtures.pipelines)
                            .pipeline(DashboardVoicePreviewFixtures.localId)?.draft
                    ),
                    hasCloudSubscription: false
                ) {}
            case .tryVoice:
                DashboardTextToSpeechTryPage(
                    host: host,
                    engine: "tts.piper",
                    language: "en_US",
                    voice: "en_US-amy-medium"
                )
            case .expose, .exposeNothing:
                DashboardVoiceExposePage(host: host, assistants: ["conversation"])
            case .exposeEntities:
                DashboardVoiceExposeEntitiesPage(
                    host: host,
                    exposure: VoiceExposure(
                        exposed: ExposedEntities(value: DashboardVoicePreviewFixtures.exposedEntities),
                        available: [.assist]
                    )
                ) { _ in }
            case .debug:
                DashboardAssistDebugPage(host: host, pipelineId: DashboardVoicePreviewFixtures.homeAssistantId)
            case .debugNoRuns:
                DashboardAssistDebugPage(host: host, pipelineId: DashboardVoicePreviewFixtures.localId)
            case .debugRun:
                DashboardAssistRunDebugPage(host: host, pipelineId: nil)
            case .assistDevices:
                DashboardAssistDevicesPage(host: host)
            }
        }
        .environmentObject(host.context)
    }

    @MainActor
    private static func host(for page: DashboardVoiceSnapshotPage) -> DashboardVoicePreviewHost {
        let host = DashboardVoicePreviewHost()
        switch page {
        case .assistantsFailed:
            host.server.failure = DashboardPanelError(message: "Unknown command.")
        case .exposeNothing:
            host.server.exposedEntities = ["exposed_entities": .object([:])]
        default:
            break
        }
        return host
    }
}
