import Foundation

/// What the preview host answers the automation, script and scene editors with: the
/// configurations of the automations, scripts and scenes of ``DashboardConfigPreviewFixtures``, as
/// the server writes them.
public enum DashboardEditorPreviewFixtures {
    /// `GET /api/config/<kind>/config/<id>`. `nil` for an id the server does not have.
    public static func config(kind: ConfigAutomationKind, id: String) -> HADashboardValue? {
        switch (kind, id) {
        case (.automation, "1700000000001"): morningLights
        case (.automation, "1700000000002"): leaveHome
        case (.automation, "1700000000003"): lowBattery
        case (.script, "goodnight"): goodNight
        case (.scene, "1700000000010"): movieNight
        default: nil
        }
    }

    /// `automation/config`, `script/config`: the configuration an entity runs with.
    public static func stateConfig(domain: AutomationsItemDomain, entityId: String) -> HADashboardValue? {
        switch entityId {
        case "automation.morning_lights": morningLights
        case "automation.leave_home": leaveHome
        case "script.goodnight": goodNight
        case "script.coffee": ["alias": "Make coffee", "sequence": [["action": "switch.turn_on"]]]
        default: nil
        }
    }

    /// An automation with something of each kind: triggers with forms, one an integration offers
    /// (which the editor shows as YAML), a condition, and actions down to a choice.
    public static let morningLights: HADashboardValue = [
        "id": "1700000000001",
        "alias": "Morning lights",
        "description": "Turns the living room lights on at sunrise on weekdays.",
        "mode": "single",
        "triggers": [
            ["trigger": "sun", "event": "sunrise", "offset": "-00:30:00"],
            ["trigger": "state", "entity_id": ["person.bruno"], "to": "home", "for": "00:05:00"],
            [
                "trigger": "light.turned_on",
                "target": ["entity_id": "light.floor_lamp"],
                "options": ["behavior": "each"],
            ],
        ],
        "conditions": [
            ["condition": "time", "after": "06:00:00", "weekday": ["mon", "tue", "wed", "thu", "fri"]],
            ["condition": "state", "entity_id": "input_boolean.guest_mode", "state": "off"],
        ],
        "actions": [
            [
                "action": "light.turn_on",
                "target": ["entity_id": "light.ceiling"],
                "data": ["brightness_pct": 60],
            ],
            ["delay": "00:10:00"],
            [
                "choose": [[
                    "conditions": [[
                        "condition": "numeric_state",
                        "entity_id": "sensor.living_room_temperature",
                        "below": 19,
                    ]],
                    "sequence": [["action": "climate.turn_on", "target": ["entity_id": "climate.living_room"]]],
                ]],
                "default": [["action": "light.turn_on", "target": ["entity_id": "light.floor_lamp"]]],
            ],
        ],
    ]

    public static let leaveHome: HADashboardValue = [
        "id": "1700000000002",
        "alias": "Turn everything off when leaving",
        "triggers": [["trigger": "zone", "entity_id": "person.bruno", "zone": "zone.home", "event": "leave"]],
        "conditions": [],
        "actions": [["action": "light.turn_off", "target": ["entity_id": "all"]]],
        "mode": "single",
    ]

    /// An automation made from a blueprint.
    public static let lowBattery: HADashboardValue = [
        "id": "1700000000003",
        "alias": "Low battery alert",
        "description": "",
        "use_blueprint": [
            "path": "homeassistant/motion_light.yaml",
            "input": ["motion_entity": "binary_sensor.motion", "light_target": ["entity_id": "light.ceiling"]],
        ],
    ]

    public static let goodNight: HADashboardValue = [
        "alias": "Good night",
        "description": "Locks the doors and turns every light off.",
        "icon": "mdi:weather-night",
        "mode": "single",
        "fields": [
            "message": ["name": "Message", "description": "What to say", "required": true, "selector": ["text": .null]],
        ],
        "sequence": [
            ["action": "light.turn_off", "target": ["entity_id": "all"]],
            ["action": "lock.lock", "target": ["entity_id": "lock.front_door"]],
            ["delay": ["seconds": 5]],
        ],
    ]

    public static let movieNight: HADashboardValue = [
        "id": "1700000000010",
        "name": "Movie night",
        "icon": "mdi:movie-open",
        "entities": [
            "light.ceiling": ["state": "on", "brightness": 80, "color_temp_kelvin": 2200],
            "light.floor_lamp": "off",
            "cover.blinds": ["state": "closed", "current_position": 0],
        ],
        "metadata": ["cover.blinds": ["entity_only": true]],
    ]

    /// `validate_config` for lists with nothing wrong.
    public static let valid: HADashboardValue = [
        "triggers": ["valid": true, "error": .null, "errors": []],
        "conditions": ["valid": true, "error": .null, "errors": []],
        "actions": ["valid": true, "error": .null, "errors": []],
    ]

    /// `device_automation/<kind>/list`.
    public static func deviceAutomations(kind: AutomationElementKind, deviceId: String) -> HADashboardValue {
        switch kind {
        case .trigger:
            [
                [
                    "trigger": "device",
                    "device_id": .string(deviceId),
                    "domain": "light",
                    "type": "turned_on",
                    "entity_id": "light.ceiling",
                ],
                [
                    "trigger": "device",
                    "device_id": .string(deviceId),
                    "domain": "light",
                    "type": "turned_off",
                    "entity_id": "light.ceiling",
                ],
            ]
        case .condition:
            [[
                "condition": "device",
                "device_id": .string(deviceId),
                "domain": "light",
                "type": "is_on",
                "entity_id": "light.ceiling",
            ]]
        case .action:
            [["device_id": .string(deviceId), "domain": "light", "type": "toggle", "entity_id": "light.ceiling"]]
        case .unknown:
            []
        }
    }

    /// The first message of `trigger_platforms/subscribe`.
    public static let triggerPlatforms: HADashboardValue = [
        "light.turned_on": [
            "target": ["entity": [["domain": ["light"]]]],
            "fields": ["behavior": [
                "required": true,
                "default": "each",
                "selector": ["automation_behavior": ["mode": "trigger"]],
            ]],
        ],
    ]

    /// The first message of `condition_platforms/subscribe`.
    public static let conditionPlatforms: HADashboardValue = [
        "light.is_on": ["target": ["entity": [["domain": ["light"]]]], "fields": .object([:])],
    ]
}
