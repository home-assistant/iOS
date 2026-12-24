import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared

extension AutomationsServerRequest {
    /// One of every request the automation, script and scene editors, the traces and the
    /// blueprints make over the WebSocket, each kind of device automation and both domains among
    /// them.
    static var webSocketSamples: [AutomationsServerRequest] {
        let trigger: HADashboardValue = ["trigger": "state", "entity_id": "light.a"]
        let condition: HADashboardValue = ["condition": "state", "entity_id": "light.a", "state": "on"]
        let action: HADashboardValue = ["action": "light.turn_on", "target": ["entity_id": "light.a"]]
        var samples: [AutomationsServerRequest] = [
            .stateConfig(domain: .automation, entityId: "automation.morning"),
            .stateConfig(domain: .script, entityId: "script.good_night"),
            .validate(triggers: [trigger], conditions: [condition], actions: [action]),
            .validate(triggers: nil, conditions: nil, actions: [action]),
            .testCondition(condition: condition, variables: ["x": 1]),
            .testCondition(condition: condition, variables: nil),
            .traces(domain: .automation, itemId: "1700000000001"),
            .trace(domain: .script, itemId: "good_night", runId: "r1"),
            .traceContexts(domain: .automation, itemId: "1700000000001"),
            .traceContexts(domain: nil, itemId: nil),
            .blueprints(domain: .automation), .blueprints(domain: .script),
            .importBlueprint(url: "https://example.com/motion.yaml"),
            .saveBlueprint(
                domain: .automation,
                path: "example/motion.yaml",
                yaml: "blueprint:\n  name: Motion",
                sourceURL: "https://example.com/motion.yaml",
                allowOverride: true
            ),
            .saveBlueprint(domain: .script, path: "a.yaml", yaml: "blueprint: {}", sourceURL: nil, allowOverride: nil),
            .deleteBlueprint(domain: .automation, path: "example/motion.yaml"),
            .substituteBlueprint(domain: .automation, path: "example/motion.yaml", input: ["motion": "binary.a"]),
            .runAutomation(entityId: "automation.morning"),
            .setAutomationEnabled(entityId: "automation.morning", isEnabled: true),
            .setAutomationEnabled(entityId: "automation.morning", isEnabled: false),
            .runScript(entityId: "script.good_night", variables: ["minutes": 5]),
            .runScript(entityId: "script.good_night", variables: nil),
            .activateScene(entityId: "scene.movie"),
            .applyScene(entities: ["light.a": ["state": "on", "brightness": 120]]),
            .runActions([action]),
        ]
        for kind in [AutomationElementKind.trigger, .condition, .action] {
            samples += [
                .deviceAutomations(kind: kind, deviceId: "d"),
                .deviceAutomationCapabilities(kind: kind, automation: ["device_id": "d", "domain": "hue"]),
            ]
        }
        return samples
    }

    /// The requests that go over the server's REST API: a configuration read, written and deleted,
    /// of each kind.
    static var restSamples: [AutomationsServerRequest] {
        ConfigAutomationKind.allCases.flatMap { kind -> [AutomationsServerRequest] in
            [
                .config(kind: kind, id: "1700000000001"),
                .save(kind: kind, id: "1700000000001", config: .object(["alias": "Morning", "description": .null])),
                .delete(kind: kind, id: "1700000000001"),
            ]
        }
    }
}
