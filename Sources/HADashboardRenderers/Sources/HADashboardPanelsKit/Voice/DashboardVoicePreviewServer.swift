import HADashboardUIKit
import SwiftUI

/// What the voice assistants' and Cloud's pages read and change when there is no server: the
/// answers of ``DashboardVoicePreviewFixtures``, kept here so
/// that what a page changes shows when it reads again. Every request is recorded.
@MainActor
public final class DashboardVoicePreviewServer: ObservableObject {
    /// What the pages asked, oldest first.
    @Published public private(set) var requests: [VoiceServerRequest] = []
    /// What the pages subscribed to, oldest first.
    @Published public private(set) var subscriptions: [VoiceServerSubscription] = []
    public var pipelines = DashboardVoicePreviewFixtures.pipelines
    public var exposedEntities = DashboardVoicePreviewFixtures.exposedEntities
    public var exposesNewEntities = true
    /// `cloud/status`: nobody signed in, unless a preview says otherwise.
    public var cloudStatus = DashboardCloudPreviewFixtures.loggedOut
    public var assistDevices = DashboardVoicePreviewFixtures.assistDevices
    /// The past runs of every pipeline, oldest first as the server lists them.
    public var pipelineRuns = DashboardVoicePreviewFixtures.pipelineRuns
    /// The aliases of the entities that have some, by entity id.
    public var aliases = DashboardVoicePreviewFixtures.aliases
    /// What every request is refused with, to draw the pages' failures; `nil` to answer.
    public var failure: DashboardPanelError?

    public init() {}

    public func answer(_ request: VoiceServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        requests.append(request)
        if let failure {
            return .failure(failure)
        }
        if let answer = DashboardCloudPreviewFixtures.answer(request, server: self) {
            return answer.mapError { DashboardPanelError(message: $0.message) }
        }
        switch request {
        case .pipelines:
            return .success(pipelines)
        case let .pipeline(id):
            let list = VoiceAssistPipelines(value: pipelines)
            let wanted = id ?? list.preferredId
            let found = pipelines["pipelines"]?.arrayValue?.first { $0["id"]?.stringValue == wanted }
            return found.map(Result.success) ?? .failure(DashboardPanelError(message: "Not found"))
        case let .createPipeline(draft):
            let created = draft.value.merging(["id": "01jnew0000000000000000000"])
            setPipelines((pipelines["pipelines"]?.arrayValue ?? []) + [created])
            return .success(created)
        case let .updatePipeline(id, draft):
            let updated = draft.value.merging(["id": .string(id)])
            setPipelines((pipelines["pipelines"]?.arrayValue ?? []).map { $0["id"]?.stringValue == id ? updated : $0 })
            return .success(updated)
        case let .deletePipeline(id):
            setPipelines((pipelines["pipelines"]?.arrayValue ?? []).filter { $0["id"]?.stringValue != id })
            return .success(.null)
        case let .setPreferredPipeline(id):
            pipelines = pipelines.merging(["preferred_pipeline": .string(id)])
            return .success(.null)
        case .exposedEntities:
            return .success(exposedEntities)
        case let .exposeEntities(assistants, entityIds, shouldExpose):
            var exposed = exposedEntities["exposed_entities"]?.objectValue ?? [:]
            for entityId in entityIds {
                exposed[entityId] = (exposed[entityId] ?? [:]).merging(
                    Dictionary(uniqueKeysWithValues: assistants.map { ($0, HADashboardValue.bool(shouldExpose)) })
                )
            }
            exposedEntities = ["exposed_entities": .object(exposed)]
            return .success(["changed_entity_ids": .array(entityIds.map(HADashboardValue.string))])
        case .exposesNewEntities:
            return .success(["expose_new": .bool(exposesNewEntities)])
        case let .setExposesNewEntities(_, exposesNew):
            exposesNewEntities = exposesNew
            return .success(.null)
        case let .entityEntries(entityIds):
            return .success(.object(Dictionary(uniqueKeysWithValues: entityIds.map { ($0, entry($0)) })))
        case let .entityEntry(entityId):
            return .success(entry(entityId))
        case let .setAliases(entityId, newAliases):
            aliases[entityId] = newAliases
            return .success(["entity_entry": entry(entityId)])
        case .assistDevices:
            return .success(assistDevices)
        case let .pipelineRuns(pipelineId):
            return .success(["pipeline_runs": pipelineRuns[pipelineId] ?? []])
        case let .pipelineRun(_, runId):
            return .success(["events": DashboardVoicePreviewFixtures.runEvents(runId)])
        default:
            return .success(DashboardVoicePreviewFixtures.answer(request))
        }
    }

    /// The answer to one of Cloud's account calls, with the code of what it is refused with.
    public func cloudAccount(_ request: VoiceServerRequest) -> Result<HADashboardValue, VoiceServerError> {
        requests.append(request)
        if let failure {
            return .failure(VoiceServerError(message: failure.message))
        }
        return DashboardCloudPreviewFixtures.answer(request, server: self) ?? .success(.null)
    }

    public func events(_ subscription: VoiceServerSubscription) -> AsyncStream<HADashboardValue> {
        subscriptions.append(subscription)
        return AsyncStream { continuation in
            if case let .runPipeline(options) = subscription {
                DashboardVoicePreviewFixtures.textRunEvents(options).forEach { continuation.yield($0) }
            }
            continuation.finish()
        }
    }

    private func setPipelines(_ list: [HADashboardValue]) {
        pipelines = [
            "pipelines": .array(list),
            "preferred_pipeline": pipelines.objectValue?["preferred_pipeline"] ?? .null,
        ]
    }

    private func entry(_ entityId: String) -> HADashboardValue {
        [
            "entity_id": .string(entityId),
            "aliases": .array((aliases[entityId] ?? []).map { $0.map(HADashboardValue.string) ?? .null }),
        ]
    }
}
