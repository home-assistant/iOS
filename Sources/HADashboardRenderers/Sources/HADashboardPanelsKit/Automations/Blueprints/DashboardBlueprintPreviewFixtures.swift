import Foundation

/// The blueprints the preview host answers with: Home Assistant's own, as a server lists them,
/// one written on the server with a section, and one it could not read.
public enum DashboardBlueprintPreviewFixtures {
    /// `blueprint/list`.
    public static func list(domain: AutomationsItemDomain) -> HADashboardValue {
        switch domain {
        case .automation: automations
        case .script: scripts
        case .unknown: [:]
        }
    }

    /// `blueprint/import`: Home Assistant's motion light for any address of GitHub or the
    /// community forums, nothing for another.
    public static func imported(url: String) -> HADashboardValue? {
        guard url.contains("github.com") || url.contains("community.home-assistant.io") else {
            return nil
        }
        return [
            "suggested_filename": "home-assistant/motion_light",
            "raw_data": .string(motionLightYAML),
            "exists": .bool(url.contains("motion_light")),
            "blueprint": motionLight,
            "validation_errors": .null,
        ]
    }

    /// `blueprint/substitute`: what the motion light makes with its inputs.
    public static func substituted(domain: AutomationsItemDomain, path: String, input: HADashboardValue)
        -> HADashboardValue? {
        guard list(domain: domain)[path]?["metadata"] != nil else {
            return nil
        }
        switch domain {
        case .automation:
            return [
                "substituted_config": [
                    "triggers": [
                        [
                            "trigger": "state",
                            "entity_id": input["motion_entity"] ?? "binary_sensor.motion",
                            "from": "off",
                            "to": "on",
                        ],
                    ],
                    "actions": [
                        ["action": "light.turn_on", "target": input["light_target"] ?? .object([:])],
                        ["delay": input["no_motion_wait"] ?? 120],
                        ["action": "light.turn_off", "target": input["light_target"] ?? .object([:])],
                    ],
                    "mode": "restart",
                ],
            ]
        case .script:
            return [
                "substituted_config": [
                    "sequence": [
                        ["action": "notify.notify", "data": ["message": input["message"] ?? ""]],
                    ],
                    "mode": "restart",
                ],
            ]
        case .unknown:
            return nil
        }
    }

    static let motionLight: HADashboardValue = [
        "metadata": [
            "name": "Motion-activated Light",
            "description": "Turn on a light when motion is detected.",
            "domain": "automation",
            "source_url": .string("https://github.com/home-assistant/core/blob/dev/homeassistant/components/automation/"
                + "blueprints/motion_light.yaml"),
            "author": "Home Assistant",
            "input": [
                "motion_entity": [
                    "name": "Motion Sensor",
                    "selector": [
                        "entity": [
                            "filter": [
                                ["device_class": ["occupancy"], "domain": ["binary_sensor"]],
                                ["device_class": ["motion"], "domain": ["binary_sensor"]],
                            ],
                            "multiple": false,
                            "reorder": false,
                        ],
                    ],
                ],
                "light_target": [
                    "name": "Light",
                    "selector": ["target": ["entity": [["domain": ["light"]]]]],
                ],
                "no_motion_wait": [
                    "name": "Wait time",
                    "description": "Time to leave the light on after last motion is detected.",
                    "default": 120,
                    "selector": [
                        "number": [
                            "min": 0.0, "max": 3600.0, "unit_of_measurement": "seconds", "step": 1.0,
                            "mode": "slider",
                        ],
                    ],
                ],
            ],
        ],
    ]

    static let motionLightYAML = """
    blueprint:
      name: Motion-activated Light
      description: Turn on a light when motion is detected.
      domain: automation
      author: Home Assistant
      input:
        motion_entity:
          name: Motion Sensor
          selector:
            entity:
              filter:
                - device_class: occupancy
                  domain: binary_sensor
                - device_class: motion
                  domain: binary_sensor
        light_target:
          name: Light
          selector:
            target:
              entity:
                domain: light
        no_motion_wait:
          name: Wait time
          description: Time to leave the light on after last motion is detected.
          default: 120
          selector:
            number:
              min: 0
              max: 3600
              unit_of_measurement: seconds

    mode: restart
    max_exceeded: silent

    triggers:
      - trigger: state
        entity_id: !input motion_entity
        from: "off"
        to: "on"

    actions:
      - alias: "Turn on the light"
        action: light.turn_on
        target: !input light_target
      - alias: "Wait until there is no motion from device"
        wait_for_trigger:
          trigger: state
          entity_id: !input motion_entity
          from: "on"
          to: "off"
      - alias: "Wait the number of seconds that has been set"
        delay: !input no_motion_wait
      - alias: "Turn off the light"
        action: light.turn_off
        target: !input light_target
    """

    static let automations: HADashboardValue = [
        "homeassistant/motion_light.yaml": motionLight,
        "homeassistant/notify_leaving_zone.yaml": [
            "metadata": [
                "name": "Zone Notification",
                "description": "Send a notification to a device when a person leaves a specific zone.",
                "domain": "automation",
                "source_url": .string(
                    "https://github.com/home-assistant/core/blob/dev/homeassistant/components/automation/"
                        + "blueprints/notify_leaving_zone.yaml"
                ),
                "author": "Home Assistant",
                "input": [
                    "person_entity": [
                        "name": "Person",
                        "selector": ["entity": ["filter": [["domain": ["person"]]], "multiple": false]],
                    ],
                    "zone_entity": [
                        "name": "Zone",
                        "selector": ["entity": ["filter": [["domain": ["zone"]]], "multiple": false]],
                    ],
                    "notify_device": [
                        "name": "Device to notify",
                        "description": .string("Device needs to run the official Home Assistant app to receive "
                            + "notifications."),
                        "selector": ["device": ["filter": [["integration": "mobile_app"]], "multiple": false]],
                    ],
                ],
            ],
        ],
        "bruno/bedtime_dimmer.yaml": [
            "metadata": [
                "name": "Bedtime dimmer",
                "description": "Dims the lights of a room **step by step** before bedtime.",
                "domain": "automation",
                "homeassistant": ["min_version": "2026.6.0"],
                "input": [
                    "bedtime": ["name": "Bedtime", "selector": ["time": .null]],
                    "lights": [
                        "name": "Lights",
                        "selector": ["entity": ["filter": [["domain": ["light"]]], "multiple": true]],
                    ],
                    "pace": [
                        "name": "Pace",
                        "icon": "mdi:speedometer",
                        "description": "How fast the lights go down.",
                        "collapsed": true,
                        "input": [
                            "minutes": [
                                "name": "Minutes before bedtime",
                                "default": 30,
                                "selector": ["number": ["min": 5, "max": 120, "unit_of_measurement": "min"]],
                            ],
                            "night_light": [
                                "name": "Leave a night light on",
                                "default": false,
                                "selector": ["boolean": .null],
                            ],
                        ],
                    ],
                ],
            ],
        ],
        "community/broken.yaml": ["error": "Invalid blueprint: expected a dictionary. Got None"],
    ]

    static let scripts: HADashboardValue = [
        "homeassistant/confirmable_notification.yaml": [
            "metadata": [
                "name": "Confirmable Notification",
                "description": .string("A script that sends an actionable notification with a confirmation before "
                    + "running the specified action."),
                "domain": "script",
                "source_url": .string(
                    "https://github.com/home-assistant/core/blob/master/homeassistant/components/script/"
                        + "blueprints/confirmable_notification.yaml"
                ),
                "author": "Home Assistant",
                "input": [
                    "notify_device": [
                        "name": "Device to notify",
                        "description": .string("Device needs to run the official Home Assistant app to receive "
                            + "notifications."),
                        "selector": ["device": ["filter": [["integration": "mobile_app"]], "multiple": false]],
                    ],
                    "title": [
                        "name": "Title",
                        "description": "The title of the button shown in the notification.",
                        "default": "",
                        "selector": ["text": ["multiline": false, "multiple": false]],
                    ],
                    "message": [
                        "name": "Message",
                        "description": "The message body",
                        "selector": ["text": ["multiline": false, "multiple": false]],
                    ],
                    "confirm_text": [
                        "name": "Confirmation Text",
                        "description": "Text to show on the confirmation button",
                        "default": "Confirm",
                        "selector": ["text": ["multiline": false, "multiple": false]],
                    ],
                    "dismiss_text": [
                        "name": "Dismiss Text",
                        "description": "Text to show on the dismiss button",
                        "default": "Dismiss",
                        "selector": ["text": ["multiline": false, "multiple": false]],
                    ],
                ],
            ],
        ],
    ]
}
