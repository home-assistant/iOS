import Foundation
import HADashboardUIKit

/// What a server answers the backups' pages with, in previews, tests and the demo app: a home
/// that backs up every night to its own disk and to a cloud drive, with three backups, one of
/// which did not reach the drive. Dates are counted back from the fixtures' noon.
public enum SystemPagesBackupFixtures {
    /// The answers ``DashboardSystemPagesPreviewHost`` starts with.
    public static var preview: SystemPagesPreviewAnswers {
        SystemPagesPreviewAnswers(
            answers: [
                "backup/info": info,
                "backup/details": ["backup": backups[0], "agent_errors": [:]],
                "backup/agents/info": agents,
                "backup/config/info": config,
                "hassio/update/config/info": updateConfig,
                "auth/sign_path": ["path": "/api/backup/download/a1?authSig=preview"],
            ],
            subscriptionMessages: ["backup/subscribe_events": [["manager_state": "idle"]]]
        )
    }

    private static let now = DashboardSystemPreviewServer.now

    private static func date(hoursAgo hours: Double) -> HADashboardValue {
        .string(ISO8601DateFormatter().string(from: now.addingTimeInterval(-hours * 3600)))
    }

    public static let agents: HADashboardValue = [
        "agents": [
            ["agent_id": "backup.local", "name": "local"],
            ["agent_id": "google_drive.home", "name": "home"],
        ],
    ]

    public static var agentList: [BackupAgent] {
        BackupAgent.list(value: agents)
    }

    static var backups: [HADashboardValue] {
        [
            [
                "backup_id": "a1",
                "name": "Automatic backup 2026.12.3",
                "date": date(hoursAgo: 7),
                "agents": [
                    "backup.local": ["size": 412_000_000, "protected": true],
                    "google_drive.home": ["size": 412_000_000, "protected": true],
                ],
                "failed_agent_ids": [],
                "failed_addons": [],
                "failed_folders": [],
                "extra_metadata": [:],
                "with_automatic_settings": true,
                "addons": [["name": "Mosquitto broker", "slug": "core_mosquitto", "version": "6.5.1"]],
                "database_included": true,
                "folders": ["media"],
                "homeassistant_included": true,
                "homeassistant_version": "2026.12.3",
            ],
            [
                "backup_id": "a0",
                "name": "Automatic backup 2026.12.2",
                "date": date(hoursAgo: 31),
                "agents": ["backup.local": ["size": 409_500_000, "protected": true]],
                "failed_agent_ids": ["google_drive.home"],
                "failed_addons": [],
                "failed_folders": [],
                "extra_metadata": [:],
                "with_automatic_settings": true,
                "addons": [],
                "database_included": true,
                "folders": [],
                "homeassistant_included": true,
                "homeassistant_version": "2026.12.2",
            ],
            [
                "backup_id": "m1",
                "name": "Before the Zigbee migration",
                "date": date(hoursAgo: 200),
                "agents": ["backup.local": ["size": 88_200_000, "protected": false]],
                "failed_agent_ids": [],
                "failed_addons": [],
                "failed_folders": [],
                "extra_metadata": [:],
                "addons": [],
                "database_included": false,
                "folders": [],
                "homeassistant_included": true,
                "homeassistant_version": "2026.11.4",
            ],
        ]
    }

    public static var info: HADashboardValue {
        [
            "backups": .array(backups),
            "agent_errors": [:],
            "agent_error_translations": [:],
            "last_attempted_automatic_backup": date(hoursAgo: 7),
            "last_completed_automatic_backup": date(hoursAgo: 7),
            "next_automatic_backup": date(hoursAgo: -17),
            "next_automatic_backup_additional": false,
            "state": "idle",
        ]
    }

    public static var config: HADashboardValue {
        [
            "config": [
                "agents": ["google_drive.home": ["protected": true]],
                "automatic_backups_configured": true,
                "create_backup": [
                    "agent_ids": ["backup.local", "google_drive.home"],
                    "include_all_addons": true,
                    "include_database": true,
                    "password": "ABCD-EFGH-IJKL-MNOP-QRST-UVWX-YZ12",
                ],
                "retention": ["copies": 3],
                "schedule": ["days": [], "recurrence": "daily"],
                "next_automatic_backup": date(hoursAgo: -17),
            ],
        ]
    }

    /// What the Supervisor backs up before an update.
    static let updateConfig: HADashboardValue = [
        "add_on_backup_before_update": true,
        "add_on_backup_retain_copies": 2,
        "core_backup_before_update": true,
    ]

    /// The settings before the automatic backups are set up.
    static var configNotSetUp: HADashboardValue {
        ["config": ["agents": [:], "automatic_backups_configured": false, "create_backup": ["agent_ids": []]]]
    }

    /// The newest of the fixture's backups, for a view drawn alone.
    public static var automaticBackup: BackupContent {
        backups.first.flatMap(BackupContent.init(value:))
            ?? BackupContent(id: "a1", name: "Automatic backup", date: now)
    }

    /// The one that did not reach every location.
    public static var failedBackup: HADashboardValue {
        backups[1]
    }
}
