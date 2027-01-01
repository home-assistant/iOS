import Foundation

/// What the preview host answers the automation, script and scene editors, the traces and the
/// blueprints with: the automations, scripts and scenes of ``DashboardConfigPreviewFixtures``,
/// written as the server writes them.
public enum DashboardAutomationsPreviewFixtures {
    /// The answer to a request, as the server gives it. What would change the server answers
    /// `null` and changes nothing.
    public static func answer(_ request: AutomationsServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case let .config(kind, id):
            guard let config = DashboardEditorPreviewFixtures.config(kind: kind, id: id) else {
                return .failure(DashboardPanelError(message: "Resource not found"))
            }
            return .success(config)
        case let .stateConfig(domain, entityId):
            guard let config = DashboardEditorPreviewFixtures.stateConfig(domain: domain, entityId: entityId) else {
                return .failure(DashboardPanelError(message: "Entity not found"))
            }
            return .success(["config": config])
        case .validate:
            return .success(DashboardEditorPreviewFixtures.valid)
        case .testCondition:
            return .success(["result": true])
        case let .deviceAutomations(kind, deviceId):
            return .success(DashboardEditorPreviewFixtures.deviceAutomations(kind: kind, deviceId: deviceId))
        case .deviceAutomationCapabilities:
            return .success(["extra_fields": []])
        case let .traces(domain, itemId):
            return .success(DashboardTracePreviewFixtures.list(domain: domain, itemId: itemId))
        case let .trace(domain, itemId, runId):
            guard let trace = DashboardTracePreviewFixtures.trace(domain: domain, itemId: itemId, runId: runId) else {
                return .failure(DashboardPanelError(message: "The trace could not be found"))
            }
            return .success(trace)
        case .traceContexts:
            return .success(DashboardTracePreviewFixtures.contexts)
        case let .blueprints(domain):
            return .success(DashboardBlueprintPreviewFixtures.list(domain: domain))
        case let .importBlueprint(url):
            guard let imported = DashboardBlueprintPreviewFixtures.imported(url: url) else {
                return .failure(DashboardPanelError(message: "Unsupported URL"))
            }
            return .success(imported)
        case let .substituteBlueprint(domain, path, input):
            guard let substituted = DashboardBlueprintPreviewFixtures.substituted(
                domain: domain,
                path: path,
                input: input
            ) else {
                return .failure(DashboardPanelError(message: "Blueprint not found"))
            }
            return .success(substituted)
        case .saveBlueprint:
            return .success(["overrides_existing": false])
        case .save, .delete, .deleteBlueprint, .runAutomation, .setAutomationEnabled, .runScript, .activateScene,
             .applyScene, .runActions:
            return .success(.null)
        }
    }

    /// What a subscription says at once, before the preview host says no more.
    public static func messages(_ subscription: AutomationsServerSubscription) -> [HADashboardValue] {
        switch subscription {
        case .triggerPlatforms: [DashboardEditorPreviewFixtures.triggerPlatforms]
        case .conditionPlatforms: [DashboardEditorPreviewFixtures.conditionPlatforms]
        case .trigger, .condition: []
        }
    }
}
