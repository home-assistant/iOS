import Foundation
import HADashboardPanelsKit

/// What the preview host answers the MQTT panel with: a device's debug information, and a few
/// messages on whatever topic is listened to. What was published is kept, for a test to read;
/// nothing is sent anywhere.
@MainActor
final class DashboardMQTTPreviewServer {
    /// The packets published from the panel, oldest first.
    private(set) var published: [MQTTMessage] = []
    /// What a topic that is listened to sends, oldest first; it then stays open.
    var messages: [HADashboardValue] = DashboardMQTTPreviewServer.messages

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: MQTTServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case let .publish(topic, payload, qos, retain):
            published.append(MQTTMessage(topic: topic, payload: payload, qos: qos, retain: retain))
            return .success(.null)
        case .deviceDebugInfo:
            return .success(Self.debugInfo)
        case .explorerStructure, .explorerDetails:
            return .failure(DashboardPanelError(message: nil))
        }
    }

    /// What the server sends to a subscription.
    func events(_ subscription: MQTTServerSubscription) -> AsyncStream<HADashboardValue> {
        let messages = messages
        return AsyncStream { continuation in
            for message in messages {
                continuation.yield(message)
            }
        }
    }

    /// Two messages of a sensor and a plug.
    static let messages: [HADashboardValue] = [
        [
            "topic": "home/kitchen/sensor",
            "payload": "{\"temperature\":21.4,\"humidity\":48}",
            "qos": 0,
            "retain": false,
        ],
        ["topic": "home/kitchen/plug/state", "payload": "ON", "qos": 1, "retain": true],
    ]

    /// `mqtt/device/debug_info`: one entity with what it was discovered from and the messages it
    /// received, and one trigger.
    static let debugInfo: HADashboardValue = [
        "entities": [[
            "entity_id": "sensor.kitchen_temperature",
            "discovery_data": [
                "topic": "homeassistant/sensor/kitchen/temperature/config",
                "payload": [
                    "name": "Temperature", "state_topic": "home/kitchen/sensor", "unit_of_measurement": "°C",
                    "value_template": "{{ value_json.temperature }}", "unique_id": "kitchen_temperature",
                ],
            ],
            "subscriptions": [[
                "topic": "home/kitchen/sensor",
                "messages": [
                    [
                        "topic": "home/kitchen/sensor", "payload": "{\"temperature\":21.4,\"humidity\":48}", "qos": 0,
                        "retain": false, "time": "2026-12-22T11:58:04+00:00",
                    ],
                    [
                        "topic": "home/kitchen/sensor", "payload": "{\"temperature\":21.5,\"humidity\":48}", "qos": 0,
                        "retain": false, "time": "2026-12-22T11:59:04+00:00",
                    ],
                ],
            ]],
            "transmitted": [],
        ]],
        "triggers": [[
            "discovery_data": [
                "topic": "homeassistant/device_automation/kitchen/button/config",
                "payload": ["automation_type": "trigger", "topic": "home/kitchen/button", "type": "button_short_press"],
            ],
        ]],
    ]
}
