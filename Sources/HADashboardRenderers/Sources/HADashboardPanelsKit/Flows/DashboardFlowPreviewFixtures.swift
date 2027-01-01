import Foundation
import HADashboardUIKit

/// The data entry flows of the fixture host: a step of each kind, the words they are said in, and
/// the integrations and helpers it can set up. Each integration's flow answers with a step of its
/// own kind, so a page can be drawn on each: `mqtt` a form, `zha` a menu, `esphome` a progress,
/// `spotify` an external step, `hue` an abort, `sun` a finished flow.
public enum DashboardFlowPreviewFixtures {
    /// The server's answer to a flow's request, as the fixture host gives it.
    public static func answer(_ request: DataEntryFlowServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case let .create(type, body):
            let handler = body["handler"]?.stringValue ?? ""
            switch type {
            case .optionsFlow: return .success(optionsStep)
            case .repairFlow: return .success(repairStep)
            default: return .success(step(for: handler))
            }
        case let .fetch(_, flowId):
            return .success(step(for: flowId))
        case let .submit(_, flowId, _):
            return .success([
                "type": "create_entry",
                "flow_id": .string(flowId),
                "handler": "mqtt",
                "title": "Mosquitto",
            ])
        case .delete:
            return .success(.null)
        case let .flowHandlers(type):
            return .success(type == .helper ? ["template", "group", "derivative"] : ["mqtt", "hue", "zha", "sun"])
        case .integrationDescriptions:
            return .success(integrationDescriptions)
        case .translations:
            return .success(["resources": .object(translations.mapValues(HADashboardValue.string))])
        }
    }

    /// The step a flow of an integration starts on.
    static func step(for handler: String) -> HADashboardValue {
        switch handler {
        case "zha":
            [
                "type": "menu", "flow_id": "zha", "handler": "zha", "step_id": "choose_formation_strategy",
                "menu_options": ["form_new_network", "reuse_settings", "choose_automatic_backup",
                                 "upload_manual_backup"],
            ]
        case "esphome":
            [
                "type": "progress", "flow_id": "esphome", "handler": "esphome", "step_id": "install",
                "progress_action": "install_firmware",
            ]
        case "spotify":
            [
                "type": "external", "flow_id": "spotify", "handler": "spotify", "step_id": "auth",
                "url": "https://accounts.spotify.com/authorize",
            ]
        case "hue":
            ["type": "abort", "flow_id": "hue", "handler": "hue", "reason": "already_configured"]
        case "sun":
            ["type": "create_entry", "flow_id": "sun", "handler": "sun", "title": "Sun"]
        default:
            mqttStep
        }
    }

    /// The MQTT broker's form, with a field of each common kind, a section and an error.
    static let mqttStep: HADashboardValue = [
        "type": "form", "flow_id": "mqtt", "handler": "mqtt", "step_id": "broker", "last_step": false,
        "errors": ["base": "cannot_connect", "port": "invalid_port"],
        "description_placeholders": ["addon": "Mosquitto broker"],
        "data_schema": [
            [
                "name": "broker",
                "type": "string",
                "required": true,
                "description": ["suggested_value": "core-mosquitto"],
            ],
            ["name": "port", "type": "integer", "required": true, "default": 1883],
            ["name": "username", "type": "string"],
            ["name": "password", "type": "string", "format": "password"],
            ["name": "protocol", "required": true, "default": "5", "selector": ["select": [
                "options": ["3.1", "3.1.1", "5"], "translation_key": "protocol",
            ]]],
            ["name": "discovery", "required": true, "default": true, "selector": ["boolean": [:]]],
            ["name": "advanced_options", "type": "expandable", "schema": [
                ["name": "keepalive", "default": 60, "selector": ["number": [
                    "min": 15, "max": 300, "unit_of_measurement": "s",
                ]]],
                ["name": "client_id", "selector": ["text": [:]]],
            ]],
        ],
    ]

    static let optionsStep: HADashboardValue = [
        "type": "form", "flow_id": "options", "handler": "01JHUE", "step_id": "init",
        "data_schema": [
            ["name": "allow_hue_groups", "default": false, "selector": ["boolean": [:]]],
            ["name": "ignore_availability", "selector": ["entity": ["multiple": true, "filter": ["domain": "light"]]]],
        ],
    ]

    static let repairStep: HADashboardValue = [
        "type": "form", "flow_id": "repair", "handler": "homeassistant", "step_id": "confirm",
        "data_schema": [],
    ]

    /// What the integrations' flows say, as the server's translations have them.
    public static let translations: [String: String] = [
        "component.mqtt.title": "MQTT",
        "component.mqtt.config.step.broker.title": "Broker options",
        "component.mqtt.config.step.broker.description": "Please enter the connection information of your MQTT broker, or use the {addon}.",
        "component.mqtt.config.step.broker.data.broker": "Broker",
        "component.mqtt.config.step.broker.data.port": "Port",
        "component.mqtt.config.step.broker.data.username": "Username",
        "component.mqtt.config.step.broker.data.password": "Password",
        "component.mqtt.config.step.broker.data.protocol": "MQTT protocol",
        "component.mqtt.config.step.broker.data.discovery": "Enable discovery",
        "component.mqtt.config.step.broker.data_description.broker": "The hostname or IP address of your MQTT broker.",
        "component.mqtt.config.step.broker.sections.advanced_options.name": "Advanced options",
        "component.mqtt.config.step.broker.sections.advanced_options.data.keepalive": "Keep alive",
        "component.mqtt.config.error.cannot_connect": "Failed to connect",
        "component.mqtt.config.error.invalid_port": "The port must be between 1 and 65535",
        "component.mqtt.selector.protocol.options.5": "5 (latest)",
        "component.zha.title": "Zigbee Home Automation",
        "component.zha.config.step.choose_formation_strategy.title": "Network formation",
        "component.zha.config.step.choose_formation_strategy.description": "Choose the network settings for your radio.",
        "component.zha.config.step.choose_formation_strategy.menu_options.form_new_network": "Erase network settings and create a new network",
        "component.zha.config.step.choose_formation_strategy.menu_options.reuse_settings": "Keep radio network settings",
        "component.zha.config.step.choose_formation_strategy.menu_options.choose_automatic_backup": "Restore an automatic backup",
        "component.zha.config.step.choose_formation_strategy.menu_options.upload_manual_backup": "Upload a manual backup",
        "component.esphome.title": "ESPHome",
        "component.esphome.config.progress.install_firmware": "Installing the firmware on your device. This takes a few minutes.",
        "component.spotify.title": "Spotify",
        "component.spotify.config.step.auth.title": "Link Spotify",
        "component.hue.title": "Philips Hue",
        "component.hue.config.abort.already_configured": "Device is already configured",
        "component.sun.title": "Sun",
        "component.hue.options.step.init.title": "Hue options",
        "component.hue.options.step.init.data.allow_hue_groups": "Allow Hue groups",
        "component.hue.options.step.init.data.ignore_availability": "Ignore connectivity status for the given devices",
        "component.homeassistant.issues.deprecated_yaml.fix_flow.step.confirm.title": "The YAML configuration is being removed",
        "component.homeassistant.issues.deprecated_yaml.fix_flow.step.confirm.description": "Remove the `{domain}` configuration from your configuration.yaml file and restart Home Assistant to fix this issue.",
    ]

    static let integrationDescriptions: HADashboardValue = [
        "core": [
            "integration": [
                "mqtt": ["name": "MQTT", "config_flow": true, "integration_type": "service"],
                "hue": ["name": "Philips Hue", "config_flow": true, "integration_type": "hub"],
                "zha": ["name": "Zigbee Home Automation", "config_flow": true, "integration_type": "hub"],
                "google": ["name": "Google", "integrations": [
                    "cast": ["name": "Google Cast", "config_flow": true],
                    "nest": ["name": "Google Nest", "config_flow": true],
                ]],
                "ikea": ["name": "IKEA", "integrations": ["tradfri": ["name": "IKEA TRÅDFRI", "config_flow": true]]],
                "command_line": ["name": "Command Line", "config_flow": false],
                "sun": ["config_flow": true, "integration_type": "service"],
            ],
            "helper": [
                "template": ["name": "Template", "config_flow": true, "integration_type": "helper"],
                "group": ["name": "Group", "config_flow": true, "integration_type": "helper"],
                "derivative": ["name": "Derivative sensor", "config_flow": true, "integration_type": "helper"],
                "input_boolean": ["name": "Toggle", "integration_type": "helper"],
                "counter": ["name": "Counter", "integration_type": "helper"],
            ],
            "translated_name": ["sun"],
        ],
        "custom": [
            "integration": ["evcnet": ["name": "50five", "config_flow": true]],
        ],
    ]
}
