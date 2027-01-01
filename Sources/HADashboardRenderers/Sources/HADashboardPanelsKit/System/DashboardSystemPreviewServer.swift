import Foundation
import HADashboardUIKit

/// What ``DashboardPanelsPreviewHost`` answers the system's pages and the developer tools with: a
/// home in Amsterdam on Home Assistant OS on a Yellow, a log with a few entries, two backups, its
/// network, analytics, Assist pipelines, dashboards and actions. Dates are counted back from `now`.
@MainActor
public final class DashboardSystemPreviewServer {
    /// Whether the server runs a Supervisor, which the storage and hardware pages read.
    public var hasSupervisor = true
    /// What the server says to every request while it is set: to draw a failure.
    public var refusal: DashboardPanelError?
    /// The backups made from the pages, kept so the demo shows them.
    public private(set) var createdBackups = 0
    /// The home's name once it was changed.
    public private(set) var locationName: String?
    /// The release the server says it runs, for a page that offers more on a later one.
    public var version: String?
    public var analytics = AnalyticsPreferences(base: true, usage: true, statistics: false, diagnostics: false)
    private let now: Date

    /// The moment the fixtures are counted back from, which a preview sets as
    /// ``EnvironmentValues/dashboardPanelNow``: noon of the fixtures' day.
    public static let now = DashboardPanelsPreviewFixtures.morning.start.addingTimeInterval(6 * 3600)

    public init(now: Date = DashboardSystemPreviewServer.now) {
        self.now = now
    }

    /// The answer to a request, as a server would give it.
    public func answer(_ request: SystemServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        if let refusal {
            return .failure(refusal)
        }
        switch request {
        case .coreConfiguration:
            var configuration = Self.coreConfiguration.objectValue ?? [:]
            if let locationName {
                configuration["location_name"] = .string(locationName)
            }
            if let version {
                configuration["version"] = .string(version)
            }
            return .success(.object(configuration))
        case let .setLocationName(name):
            locationName = name
            return .success(.null)
        case .systemLog:
            return .success(systemLog)
        case let .supervisor(endpoint):
            guard hasSupervisor else {
                return .failure(DashboardPanelError(message: "No Supervisor"))
            }
            return .success(Self.supervisor(endpoint))
        case .backups:
            return .success(backups)
        case .createBackup:
            createdBackups += 1
            return .success(["backup_job_id": "preview"])
        case .analytics:
            return .success(["preferences": analytics.value, "onboarded": true])
        case let .setAnalytics(preferences):
            analytics = preferences
            return .success(["preferences": preferences.value])
        default:
            return .success(DashboardSystemPreviewFixtures.answer(request, now: now))
        }
    }

    /// `get_config` of a home in Amsterdam.
    static let coreConfiguration: HADashboardValue = [
        "location_name": "Home",
        "latitude": 52.3731339,
        "longitude": 4.8903147,
        "elevation": 4,
        "unit_system": ["length": "km", "mass": "g", "temperature": "°C", "volume": "L"],
        "time_zone": "Europe/Amsterdam",
        "currency": "EUR",
        "country": "NL",
        "language": "en",
        "version": "2026.12.1",
        "external_url": "https://home.example.com",
        "internal_url": .null,
        "config_source": "storage",
        "components": [
            "backup", "hassio", "recorder", "hardware", "analytics", "assist_pipeline", "conversation", "cloud",
            "lovelace", "energy", "network", "system_log",
        ],
    ]

    private func date(_ interval: TimeInterval) -> HADashboardValue {
        .number(now.addingTimeInterval(interval).timeIntervalSince1970)
    }

    private func isoDate(_ interval: TimeInterval) -> HADashboardValue {
        .string(ISO8601DateFormatter().string(from: now.addingTimeInterval(interval)))
    }

    private var systemLog: HADashboardValue {
        [
            [
                "name": "homeassistant.components.hue.light",
                "message": ["Unable to reach bridge 192.0.2.30", "Bridge 192.0.2.30 timed out"],
                "level": "ERROR",
                "source": ["components/hue/light.py", 112],
                "exception": "TimeoutError: timed out\n  File \"aiohue/v2/__init__.py\", line 205, in request",
                "count": 4,
                "timestamp": date(-600),
                "first_occurred": date(-3 * 3600),
            ],
            [
                "name": "custom_components.solar_forecast.sensor",
                "message": ["Forecast for tomorrow is not available yet"],
                "level": "WARNING",
                "source": ["custom_components/solar_forecast/sensor.py", 48],
                "exception": "",
                "count": 1,
                "timestamp": date(-1800),
                "first_occurred": date(-1800),
            ],
            [
                "name": "homeassistant.core",
                "message": ["Something is blocking Home Assistant from wrapping up the start up phase"],
                "level": "CRITICAL",
                "source": ["core.py", 902],
                "exception": "",
                "count": 1,
                "timestamp": date(-5 * 3600),
                "first_occurred": date(-5 * 3600),
            ],
        ]
    }

    private var backups: HADashboardValue {
        var list: [HADashboardValue] = [
            [
                "backup_id": "a1b2c3", "name": "Automatic backup 2026.12.1", "date": isoDate(-6 * 3600),
                "agents": ["backup.local": ["size": 412_000_000, "protected": true], "cloud.cloud": [
                    "size": 412_000_000, "protected": true,
                ]],
                "with_automatic_settings": true, "homeassistant_included": true, "database_included": true,
                "homeassistant_version": "2026.12.1", "addons": [], "folders": [], "failed_agent_ids": [],
            ],
            [
                "backup_id": "d4e5f6", "name": "Before upgrading", "date": isoDate(-9 * 24 * 3600),
                "agents": ["backup.local": ["size": 398_000_000, "protected": false]],
                "with_automatic_settings": false, "homeassistant_included": true, "database_included": false,
                "homeassistant_version": "2026.11.3", "addons": [], "folders": ["media"], "failed_agent_ids": [],
            ],
        ]
        for index in 0 ..< createdBackups {
            list.insert([
                "backup_id": .string("new\(index)"), "name": "Manual backup", "date": isoDate(0),
                "agents": ["backup.local": ["size": 415_000_000, "protected": true]],
                "with_automatic_settings": true, "homeassistant_included": true, "database_included": true,
                "homeassistant_version": "2026.12.1", "addons": [], "folders": [], "failed_agent_ids": [],
            ], at: 0)
        }
        return [
            "backups": .array(list),
            "agent_errors": [:],
            "last_attempted_automatic_backup": isoDate(-6 * 3600),
            "last_completed_automatic_backup": isoDate(-6 * 3600),
            "next_automatic_backup": isoDate(18 * 3600),
            "next_automatic_backup_additional": false,
            "state": "idle",
        ]
    }

    private static func supervisor(_ endpoint: SupervisorEndpoint) -> HADashboardValue {
        switch endpoint {
        case .host:
            [
                "hostname": "homeassistant", "operating_system": "Home Assistant OS 17.0", "disk_total": 116.7,
                "disk_used": 28.4, "disk_free": 83.5, "disk_life_time": 4, "chassis": "embedded",
                "kernel": "6.12.40-haos",
            ]
        case .operatingSystem:
            ["version": "17.0", "version_latest": "17.0", "board": "yellow", "data_disk": "/dev/mmcblk0p8"]
        case .hardware:
            ["devices": []]
        case .supervisor:
            ["version": "2026.12.0", "channel": "stable", "healthy": true, "supported": true]
        case .info:
            [
                "supervisor": "2026.12.0", "homeassistant": "2026.12.1", "hassos": "17.0", "machine": "yellow",
                "operating_system": "Home Assistant OS 17.0", "channel": "stable",
            ]
        }
    }
}
