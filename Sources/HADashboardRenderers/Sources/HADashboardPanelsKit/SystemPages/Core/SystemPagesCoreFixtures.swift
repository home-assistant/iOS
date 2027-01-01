import Foundation
import HADashboardUIKit

/// What a server answers the core's settings pages of this folder with, in previews, tests and the
/// demo app: the home in Amsterdam on Home Assistant OS of ``DashboardSystemPreviewServer``, its
/// system log and log files.
@MainActor
public enum SystemPagesCoreFixtures {
    /// The answers ``DashboardSystemPagesPreviewHost`` starts with.
    public static var preview: SystemPagesPreviewAnswers {
        SystemPagesPreviewAnswers(answers: answers, subscriptionMessages: subscriptionMessages)
    }

    /// `get_config` of a server that runs no Supervisor: only Home Assistant Core's logs.
    public static var coreConfigWithoutSupervisor: HADashboardValue {
        var configuration = DashboardSystemPreviewServer.coreConfiguration.objectValue ?? [:]
        configuration["components"] = ["backup", "recorder", "analytics", "network", "system_log", "labs", "ai_task"]
        return .object(configuration)
    }

    private static var answers: [String: HADashboardValue] {
        var answers: [String: HADashboardValue] = [
            "get_config": DashboardSystemPreviewServer.coreConfiguration,
            "GET /api/error_log": .string(coreLog),
            "GET /api/hassio/core/logs": .string(coreLog),
            "GET /api/hassio/supervisor/logs": .string(supervisorLog),
            "GET /api/hassio/host/logs": .string(hostLog),
            "supervisor/api GET /addons": [
                "addons": [
                    ["slug": "core_mosquitto", "name": "Mosquitto broker", "version": "6.5.2", "icon": true],
                    ["slug": "a0d7b954_vscode", "name": "Studio Code Server", "version": "5.19.3", "icon": true],
                    ["slug": "core_samba", "name": "Samba share", "version": .null],
                ],
            ],
        ]
        answers["frontend/get_translations"] = translations
        answers["labs/list"] = labFeatures
        answers["ai_task/preferences/get"] = [
            "gen_data_entity_id": "ai_task.openai_ai_task",
            "allow_automatic_evaluation": false,
        ]
        answers["config_entries/get"] = [
            [
                "entry_id": "mcp_server_1", "domain": "mcp_server", "title": "Assist", "state": "loaded",
                "source": "user", "supports_options": true, "disabled_by": .null,
            ],
        ]
        answers["llm/api/list"] = [
            "apis": [["id": "stateless_assist", "name": "Stateless Assist"], ["id": "assist", "name": "Assist"]],
        ]
        answers["config/entity_registry/settings/get"] = ["entity_id_parts": ["area", "device", "entity"]]
        answers["slugify"] = ["slug": "living_room_thermostat_temperature"]
        answers["integration/setup_info"] = [
            ["domain": "zha", "seconds": 12.431],
            ["domain": "hue", "seconds": 3.2],
            ["domain": "met", "seconds": 0.514],
            ["domain": "sun", "seconds": 0.02],
        ]
        answers["manifest/list"] = [
            ["domain": "zha", "name": "Zigbee Home Automation", "is_built_in": true],
            ["domain": "hue", "name": "Philips Hue", "is_built_in": true],
        ]
        answers["supervisor/api GET /resolution/info"] = ["unhealthy": [], "unsupported": ["software"]]
        answers["supervisor/api GET /core/stats"] = ["cpu_percent": 3.2, "memory_percent": 11.8]
        answers["supervisor/api GET /supervisor/stats"] = ["cpu_percent": 0.4, "memory_percent": 2.1]
        if case let .success(log) = DashboardSystemPreviewServer().answer(.systemLog) {
            answers["system_log/list"] = log
        }
        return answers
    }

    private static var subscriptionMessages: [String: [HADashboardValue]] {
        [
            "system_health/info": systemHealth,
            "system_log/subscribe_raw": [
                [
                    .string(
                        "2026-06-01 11:59:51.004 ERROR (MainThread) [homeassistant.components.hue.light] Unable to "
                            + "reach bridge 192.0.2.30"
                    ),
                    .string(
                        "2026-06-01 11:59:58.310 ERROR (MainThread) [homeassistant.components.hue.light] Bridge "
                            + "192.0.2.30 timed out"
                    ),
                ],
            ],
        ]
    }

    private static let coreLog = [
        "2026-06-01 11:42:07.512 INFO (MainThread) [homeassistant.setup] Setting up hue",
        "2026-06-01 11:50:00.123 WARNING (MainThread) [custom_components.solar_forecast.sensor] Forecast for "
            + "tomorrow is not available yet",
        "2026-06-01 11:59:51.004 ERROR (MainThread) [homeassistant.components.hue.light] Unable to reach "
            + "bridge 192.0.2.30",
        "Traceback (most recent call last):",
        "  File \"aiohue/v2/__init__.py\", line 205, in request",
        "TimeoutError: timed out",
    ].joined(separator: "\n")

    private static let supervisorLog = [
        "\u{1B}[32m2026-06-01 11:40:02.118 INFO (MainThread) [supervisor.core] Supervisor is up and running\u{1B}[0m",
        "\u{1B}[32m2026-06-01 11:45:10.402 INFO (MainThread) [supervisor.backups.manager] Backup a1b2c3 completed"
            + "\u{1B}[0m",
        "\u{1B}[33m2026-06-01 11:58:44.930 WARNING (MainThread) [supervisor.addons.options] Option 'logins' is "
            + "deprecated\u{1B}[0m",
    ].joined(separator: "\n")

    private static let hostLog = [
        "2026-06-01 11:39:58.001 homeassistant kernel: usb 1-1.3: new full-speed USB device number 4",
        "2026-06-01 11:39:59.220 homeassistant systemd[1]: Started Docker Application Container Engine.",
    ].joined(separator: "\n")

    /// `labs/list`, as the demo server answers it, the first feature turned on.
    static let labFeatures: HADashboardValue = [
        "features": [
            [
                "preview_feature": "snapshots",
                "domain": "analytics",
                "enabled": true,
                "is_built_in": true,
                "feedback_url": "https://forms.gle/GqvRmgmghSDco8M46",
                "learn_more_url": "https://www.home-assistant.io/blog/2026/02/02/about-device-database/",
                "report_issue_url": "https://github.com/OHF-Device-Database/device-database/issues/new",
            ],
            [
                "preview_feature": "two_way_audio",
                "domain": "camera",
                "enabled": false,
                "is_built_in": true,
                "feedback_url": "https://forms.gle/YjoL6e6dtU4F9WBZ6",
                "learn_more_url": "",
                "report_issue_url": "",
            ],
            [
                "preview_feature": "winter_mode",
                "domain": "frontend",
                "enabled": false,
                "is_built_in": true,
                "feedback_url": "",
                "learn_more_url": "",
                "report_issue_url": "",
            ],
        ],
    ]

    /// `frontend/get_translations` of the `system_health` and `preview_features` categories, for
    /// the fixture's checks and features (the preview host answers by the command alone).
    static let translations: HADashboardValue = [
        "resources": [
            "component.analytics.preview_features.snapshots.name": "Snapshots",
            "component.analytics.preview_features.snapshots.description":
                "Share anonymised device information to help build the **Open Home Foundation Device Database**.",
            "component.camera.preview_features.two_way_audio.name": "Two-way audio",
            "component.camera.preview_features.two_way_audio.description": "Talk back through cameras that support it.",
            "component.frontend.preview_features.winter_mode.name": "Winter mode",
            "component.frontend.preview_features.winter_mode.description": "Adds falling snow to your screen.",
            "component.homeassistant.system_health.info.version": "Version",
            "component.homeassistant.system_health.info.installation_type": "Installation type",
            "component.homeassistant.system_health.info.python_version": "Python version",
            "component.homeassistant.system_health.info.os_name": "Operating system family",
            "component.homeassistant.system_health.info.timezone": "Timezone",
            "component.cloud.system_health.info.logged_in": "Logged in",
            "component.cloud.system_health.info.can_reach_cloud": "Reach Home Assistant Cloud",
            "component.recorder.system_health.info.estimated_db_size": "Estimated database size (MiB)",
        ],
    ]

    /// What the system health subscription sends: everything known, a check that ends, the end.
    static let systemHealth: [HADashboardValue] = [
        [
            "type": "initial",
            "data": [
                "homeassistant": [
                    "info": [
                        "version": "core-2026.12.3",
                        "installation_type": "Home Assistant OS",
                        "python_version": "3.14.2",
                        "os_name": "Linux",
                        "timezone": "Europe/Amsterdam",
                    ],
                ],
                "cloud": [
                    "manage_url": "/config/cloud",
                    "info": ["logged_in": false, "can_reach_cloud": ["type": "pending"]],
                ],
                "recorder": ["info": ["estimated_db_size": "412.50 MiB"]],
            ],
        ],
        [
            "type": "update",
            "domain": "cloud",
            "key": "can_reach_cloud",
            "success": false,
            "error": ["type": "failed", "error": "unreachable", "more_info": "https://nabucasa.com"],
        ],
        ["type": "finish"],
    ]
}
