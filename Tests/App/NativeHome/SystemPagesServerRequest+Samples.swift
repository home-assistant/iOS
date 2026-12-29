import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared

extension SystemPagesServerRequest {
    /// One of every request the system's pages make, with what each carries: the nulls some are
    /// sent with, the backups' key, a Supervisor's post among its gets.
    static var samples: [SystemPagesServerRequest] {
        backupSamples + coreSamples + machineSamples + toolsSamples
    }

    /// The requests sent over the WebSocket.
    static var webSocketSamples: [SystemPagesServerRequest] {
        samples.filter {
            if case .webSocket = $0.call.transport {
                return true
            }
            return false
        }
    }

    /// The requests sent over REST.
    static var restSamples: [SystemPagesServerRequest] {
        [
            .errorLog, .supervisorLog(provider: "core", lines: 100, boot: 0),
            .supervisorLog(provider: "core_ssh", lines: 500, boot: -1),
            .setState(entityId: "sensor.outside", state: "21", attributes: ["unit_of_measurement": "°C"]),
            .eventListeners, .deleteConfigEntry(entryId: "01JENTRY"),
            .uploadBackup(BackupUpload(
                file: URL(fileURLWithPath: "/tmp/night.tar"),
                agentIds: ["backup.local", "onedrive.Tom & Kim"]
            )),
        ]
    }

    private static var backupSamples: [SystemPagesServerRequest] {
        [
            .backupInfo, .backupDetails(id: "abc123"), .backupAgents, .backupConfig,
            .updateBackupConfig(BackupConfigUpdate(value: [
                "create_backup": ["password": "KEY-1234"],
                "retention": .object(["copies": 3, "days": .null]),
            ])),
            .generateAutomaticBackup,
            .generateBackup(BackupGenerateParameters(
                agentIds: ["backup.local"],
                includeDatabase: false,
                includeHomeAssistant: true,
                name: "Night",
                password: "KEY-1234"
            )),
            .deleteBackup(id: "abc123"),
            .restoreBackup(BackupRestoreParameters(backupId: "abc123", agentId: "backup.local", password: "KEY-1234")),
            .canDecryptBackupOnDownload(id: "abc123", agentId: "backup.local", password: "KEY-1234"),
            .signPath(BackupDownload.path(backupId: "abc123", agentId: "backup.local", password: nil), expires: nil),
            .signPath(
                BackupDownload.path(backupId: "abc123", agentId: "backup.local", password: "KEY-1234"),
                expires: 30
            ),
            .signPath(LogsPaths.errorLog, expires: nil),
            .signPath(LogsPaths.supervisorLog(provider: "core", lines: 500), expires: nil),
            .setSupervisorUpdateConfig(SupervisorUpdateSettings(backsUpApps: true, appBackupCopies: 2)),
            .setDefaultBackupMount(name: "nas_backup"), .setDefaultBackupMount(name: nil),
        ]
    }

    private static var coreSamples: [SystemPagesServerRequest] {
        [
            .coreConfig, .systemLog, .clearSystemLog, .installedApps,
            .updateCoreConfig(CoreConfigUpdate(locationName: "Cabin", currency: "EUR", updateUnits: true)),
            .detectCoreConfig, .reloadAll, .restartHomeAssistant(safeMode: false),
            .restartHomeAssistant(safeMode: true),
            .hostInfo, .rebootHost, .shutdownHost, .supervisorResolution, .supervisorContainerStats(container: "core"),
            .supervisorContainerStats(container: "supervisor"), .systemHealthTranslations(language: "en"),
            .integrationSetups, .integrationManifests, .entitySources, .labFeatures,
            .previewFeatureTranslations(language: "nl"),
            .updateLabFeature(domain: "kitchen_sink", previewFeature: "special", enabled: true, createBackup: true),
            .supervisorUpdateConfig, .entityRegistrySettings, .updateEntityIdFormat([.area, .device, .entity]),
            .updateEntityIdFormat(nil), .slugify("Living Room"), .aiTaskPreferences,
            .setAITaskPreferences(AITaskPreferencesUpdate(entities: [.genData: nil])),
            .languageModelAPIs, .configEntries(domain: "mcp_server"), .enableConfigEntry(entryId: "01JENTRY"),
        ]
    }

    private static var machineSamples: [SystemPagesServerRequest] {
        [
            .networkAdapters, .configureNetworkAdapters(["en0"]), .networkURLs,
            .saveNetworkURLs(external: "https://example.org", internal: nil), .networkCloudStatus, .httpConfig,
            .saveHTTPConfig(["server_port": 8123]), .saveHTTPConfig(nil), .promoteHTTPConfig, .supervisorNetworkInfo,
            .updateNetworkInterface("end0.100", options: ["ipv4": ["method": "auto"]]),
            .scanAccessPoints(interface: "wlan0"), .setHostname("homeassistant"), .hardwareInfo, .operatingSystemInfo,
            .supervisorHardware, .supervisorMounts, .reloadMount(name: "nas_media"), .dataDisks,
            .moveDataDisk(device: "/dev/sda"),
        ]
    }

    private static var toolsSamples: [SystemPagesServerRequest] {
        let start = Date(timeIntervalSince1970: 1_797_000_000)
        return [
            .statisticIds, .validateStatistics, .updateStatisticsIssues,
            .updateStatisticsMetadata(statisticId: "sensor.energy", unit: nil, unitClass: nil),
            .clearStatistics(statisticIds: ["sensor.energy"], range: nil),
            .clearStatistics(statisticIds: ["sensor.energy"], range: DateInterval(start: start, duration: 3600)),
            .statisticsDuringPeriod(start: start, end: nil, statisticIds: ["sensor.energy"], period: .hour, types: nil),
            .adjustStatisticsSum(statisticId: "sensor.energy", start: start, adjustment: 1.5, unit: nil),
        ] + restSamples
    }

    /// The fields the request is sent with, as the intent reads them from its JSON.
    var sentFields: [String: Any]? {
        call.fields.jsonText?.data(using: .utf8)
            .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
    }

    /// The requests whose fields carry the key backups are encrypted with.
    var carriesBackupKey: Bool {
        switch self {
        case .updateBackupConfig, .generateBackup, .restoreBackup, .canDecryptBackupOnDownload, .signPath: true
        default: false
        }
    }
}
