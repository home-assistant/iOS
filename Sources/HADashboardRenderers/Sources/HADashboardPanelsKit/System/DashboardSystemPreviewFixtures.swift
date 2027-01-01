import Foundation
import HADashboardUIKit

/// The answers of ``DashboardSystemPreviewServer`` that never change: the network, the hardware,
/// the Assist pipelines, what is exposed to voice assistants, the dashboards, the actions and the
/// statistics.
enum DashboardSystemPreviewFixtures {
    static func answer(_ request: SystemServerRequest, now: Date) -> HADashboardValue {
        switch request {
        case .network:
            network
        case .integrationSetups:
            DashboardStartupPreviewFixtures.integrationSetups
        case .networkURLs:
            ["internal": .null, "external": "https://home.example.com", "cloud": .null]
        case .hardware:
            hardware
        case .databaseUsage:
            databaseUsage(now: now)
        case .checkConfiguration:
            ["result": "valid", "errors": .null, "warnings": .null]
        case .errorLog:
            .string([
                "2026-06-01 11:50:00.123 WARNING (MainThread) [custom_components.solar_forecast.sensor] Forecast for "
                    + "tomorrow is not available yet",
                "2026-06-01 11:59:51.004 ERROR (MainThread) [homeassistant.components.hue.light] Unable to reach "
                    + "bridge 192.0.2.30",
            ].joined(separator: "\n"))
        case .dashboards:
            [
                [
                    "id": "rooms", "url_path": "lovelace-rooms", "title": "Rooms", "icon": "mdi:floor-plan",
                    "mode": "storage", "require_admin": false, "show_in_sidebar": true,
                ],
                [
                    "id": "wall", "url_path": "wall-tablet", "title": "Wall tablet", "icon": "mdi:tablet",
                    "mode": "yaml", "require_admin": true, "show_in_sidebar": false,
                ],
            ]
        case .panels:
            [
                "home": ["component_name": "home", "url_path": "home", "icon": "mdi:home", "title": .null,
                         "show_in_sidebar": true, "require_admin": false],
                "light": ["component_name": "light", "url_path": "light", "icon": "mdi:lamps", "title": .null,
                          "show_in_sidebar": false, "require_admin": false],
                "energy": ["component_name": "energy", "url_path": "energy", "icon": "mdi:lightning-bolt",
                           "title": "energy", "show_in_sidebar": true, "require_admin": false],
            ]
        case .actions:
            [
                "light": [
                    "turn_on": [
                        "name": "Turn on", "description": "Turns on one or more lights.", "target": ["entity": []],
                        "fields": [
                            "brightness_pct": ["name": "Brightness", "description": "Brightness in percent.",
                                               "example": "47", "selector": ["number": ["min": 0, "max": 100]]],
                            "profile": ["name": "Profile", "description": "Name of a light profile to use.",
                                        "example": "relax"],
                        ],
                    ],
                ],
                "automation": ["reload": ["name": "Reload", "description": "Reloads the automations."]],
                "template": ["reload": ["name": "Reload", "description": "Reloads template entities."]],
                "weather": [
                    "get_forecasts": [
                        "name": "Get forecasts", "description": "Gets weather forecasts.", "target": ["entity": []],
                        "fields": ["type": ["name": "Forecast type", "example": "daily", "required": true]],
                        "response": ["optional": false],
                    ],
                ],
            ]
        case let .performAction(_, _, _, _, returnsResponse):
            returnsResponse ? ["response": ["weather.home": ["forecast": [["condition": "sunny", "temperature": 21]]]]]
                : ["response": .null]
        case .statisticIds:
            [
                [
                    "statistic_id": "sensor.grid_import",
                    "statistics_unit_of_measurement": "kWh",
                    "source": "recorder",
                    "name": .null,
                    "has_sum": true,
                ],
                [
                    "statistic_id": "sensor.solar_production",
                    "statistics_unit_of_measurement": "kWh",
                    "source": "recorder",
                    "name": .null,
                    "has_sum": true,
                ],
                [
                    "statistic_id": "opower:elec_cost",
                    "statistics_unit_of_measurement": "EUR",
                    "source": "opower",
                    "name": "Electricity cost",
                    "has_sum": true,
                ],
            ]
        case .validateStatistics:
            ["sensor.solar_production": [["type": "units_changed", "data": [
                "statistic_id": "sensor.solar_production", "state_unit": "Wh", "metadata_unit": "kWh",
            ]]]]
        case .parseSentences:
            ["results": [
                [
                    "match": true, "sentence_template": "turn on [the] {name}", "source": "builtin",
                    "intent": ["name": "HassTurnOn"],
                    "slots": ["name": "ceiling light"],
                    "details": ["name": ["name": "name", "value": "light.ceiling", "text": "ceiling light"]],
                ],
                .null,
            ]]
        case .fireEvent:
            ["context": ["id": "01JX0000000000000000000000"]]
        case .assistPipelines:
            pipelines
        case .exposedEntities:
            [
                "exposed_entities": [
                    "light.ceiling": ["conversation": true, "cloud.alexa": true, "cloud.google_assistant": false],
                    "light.floor_lamp": ["conversation": true],
                    "cover.blinds": ["conversation": true, "cloud.google_assistant": true],
                    "lock.front_door": ["conversation": false],
                ],
            ]
        default:
            [:]
        }
    }

    private static let pipelines: HADashboardValue = [
        "pipelines": [
            [
                "id": "cloud", "name": "Home Assistant Cloud", "language": "en", "conversation_engine": "homeassistant",
                "conversation_language": "en", "stt_engine": "cloud", "stt_language": "en-US", "tts_engine": "cloud",
                "tts_language": "en-US", "tts_voice": "JennyNeural", "wake_word_entity": .null,
                "wake_word_id": .null,
            ],
            [
                "id": "local", "name": "Local", "language": "nl", "conversation_engine": "homeassistant",
                "conversation_language": "nl", "stt_engine": "stt.faster_whisper", "stt_language": "nl",
                "tts_engine": "tts.piper", "tts_language": "nl_NL", "tts_voice": "nl_NL-mls-medium",
                "wake_word_entity": "wake_word.openwakeword", "wake_word_id": "ok_nabu",
            ],
        ],
        "preferred_pipeline": "cloud",
    ]

    private static let network: HADashboardValue = [
        "adapters": [
            [
                "name": "end0", "index": 2, "enabled": true, "auto": true, "default": true,
                "ipv4": [["address": "192.0.2.10", "network_prefix": 24]],
                "ipv6": [["address": "2001:db8::10", "flowinfo": 0, "scope_id": 0, "network_prefix": 64]],
            ],
            [
                "name": "wlan0", "index": 3, "enabled": false, "auto": false, "default": false,
                "ipv4": [], "ipv6": [],
            ],
        ],
        "configured_adapters": [],
    ]

    private static let hardware: HADashboardValue = [
        "hardware": [
            [
                "board": ["hassio_board_id": "yellow", "manufacturer": "homeassistant", "model": "yellow"],
                "dongle": .null, "config_entries": ["yellow"], "name": "Home Assistant Yellow",
                "url": "https://yellow.home-assistant.io/documentation/",
            ],
            [
                "board": .null,
                "dongle": [
                    "vid": "10C4", "pid": "EA60", "serial_number": "ab12", "manufacturer": "Nabu Casa",
                    "description": "ZBT-2",
                ],
                "config_entries": ["zha"], "name": "Home Assistant Connect ZBT-2", "url": .null,
            ],
        ],
    ]

    private static func databaseUsage(now: Date) -> HADashboardValue {
        [
            "generated_at": .string(ISO8601DateFormatter().string(from: now.addingTimeInterval(-1200))),
            "duration": 1.4,
            "total_bytes": 182_000_000,
            "free_bytes": 12_400_000,
            "wal_bytes": 4_100_000,
            "tables": .null,
            "entities": [
                [
                    "entity_id": "sensor.grid_import",
                    "states": 120_400,
                    "states_bytes": 31_000_000,
                    "attributes_bytes": 2_000_000,
                ],
                [
                    "entity_id": "sensor.solar_production",
                    "states": 48200,
                    "states_bytes": 12_000_000,
                    "attributes_bytes": 900_000,
                ],
                ["entity_id": "light.ceiling", "states": 3200, "states_bytes": 800_000, "attributes_bytes": 1_200_000],
                ["entity_id": .null, "states": 900, "states_bytes": 200_000, "attributes_bytes": 0],
            ],
            "statistics": [],
        ]
    }

    /// Two events a few moments apart, then nothing more.
    static func events(ofType eventType: String) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            continuation.yield([
                "event_type": .string(eventType.isEmpty ? "state_changed" : eventType),
                "data": ["entity_id": "light.kitchen", "new_state": ["state": "on"]],
                "origin": "LOCAL",
                "time_fired": "2026-06-01T12:00:00.000000+00:00",
                "context": ["id": "01JX0000000000000000000000", "parent_id": .null, "user_id": .null],
            ])
            continuation.finish()
        }
    }
}
