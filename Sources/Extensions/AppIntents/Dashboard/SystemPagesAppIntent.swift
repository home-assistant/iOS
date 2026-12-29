import AppIntents
import Foundation
import Shared

/// Reads what the system's pages, the developer tools and the discovery browsers show, or asks the
/// server for what they do: the backups and their settings, the home's information, the logs, a
/// restart, the preview features, the network and the HTTP server, the hardware and the storage,
/// the statistics' fixes. Hands back the server's reply as JSON.
///
/// What it is sent is never logged from here: some of it is the key backups are encrypted with.
struct SystemPagesAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "System pages"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the system's pages', by its WebSocket name.
    @Parameter(title: "Command")
    var command: String

    /// The command's fields, as JSON: a `null` among them is sent as one.
    @Parameter(title: "Data")
    var dataJSON: String

    init() {}

    init(serverId: String, command: DashboardServerCommand, dataJSON: String) {
        self.serverId = serverId
        self.command = command.rawValue
        self.dataJSON = dataJSON
    }

    /// Only the system's pages' commands are sent from here.
    static let commands: Set<DashboardServerCommand> = [
        // Backups.
        .backupInfo, .backupDetails, .backupAgents, .backupConfig, .updateBackupConfig, .generateBackup,
        .generateChosenBackup, .deleteBackup, .restoreBackup, .canDecryptBackupOnDownload, .signPath,
        // The core's settings and the logs.
        .serverConfiguration, .systemLog, .callService, .supervisorAPI, .updateCoreConfiguration,
        .detectCoreConfiguration, .translations, .integrationSetupInfo, .manifests, .entitySources, .labFeatures,
        .updateLabFeature, .supervisorUpdateConfig, .setSupervisorUpdateConfig, .entityRegistrySettings,
        .updateEntityRegistrySettings, .slugify, .aiTaskPreferences, .setAITaskPreferences, .languageModelAPIs,
        .configEntries, .disableConfigEntry,
        // The machine: network, storage, hardware.
        .network, .configureNetwork, .networkURLs, .cloudStatus, .httpConfig, .configureHTTP, .promoteHTTPConfig,
        .hardwareInfo,
        // The developer tools.
        .statisticIds, .validateStatistics, .updateStatisticsIssues, .updateStatisticsMetadata, .clearStatistics,
        .statistics, .adjustSumStatistics,
    ]

    /// The commands whose fields carry the key backups are encrypted with, as a field or in the
    /// path of a download, which are in no log.
    static let secretCommands: Set<DashboardServerCommand> = [
        .updateBackupConfig, .generateChosenBackup, .restoreBackup, .canDecryptBackupOnDownload, .signPath,
    ]

    /// What a request to sign a path holds, and nothing else.
    static let signPathFields: Set<String> = ["path", "expires"]

    /// The one integration whose entries the pages read.
    static let mcpServerDomain = "mcp_server"

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard commands.contains(command) else {
            return false
        }
        switch command {
        case .updateCoreConfiguration:
            // Only the home's information, or the addresses the server tells other devices.
            return SystemPagesCoreConfigField.allows(fields: fields)
        case .supervisorAPI:
            return SystemPagesSupervisorEndpoint.allows(fields: fields)
        case .callService:
            return SystemPagesAction.allows(fields: fields)
        case .translations:
            return SystemPagesTranslationCategory.allows(fields: fields)
        case .configEntries:
            // Only the MCP server's entries, which its section shows.
            return Set(fields.keys) == ["domain"] && fields["domain"] as? String == mcpServerDomain
        case .disableConfigEntry:
            // The pages enable an entry again, and disable none.
            return Set(fields.keys) == ["entry_id", "disabled_by"] && fields["disabled_by"] is NSNull
        case .signPath:
            // Only a download the pages offer is signed: a backup, or a log.
            return Set(fields.keys).isSubset(of: signPathFields)
                && (fields["path"] as? String).flatMap(SystemPagesDownload.init(path:)) != nil
        default:
            return true
        }
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let command = DashboardServerCommand(rawValue: command),
              let data = dataJSON.data(using: .utf8),
              let fields = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              Self.allows(command, fields: fields) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return try await .result(value: AppIntentServerAPI.reply(to: command, on: server(), data: fields))
    }
}
