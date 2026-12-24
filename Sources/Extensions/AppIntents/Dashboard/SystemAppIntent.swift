import AppIntents
import Foundation
import Shared

/// Reads what the system's settings pages and the developer tools show, or asks the server to do
/// what they offer: the log, the network, the hardware, the backups, the analytics, the voice
/// assistants, the dashboards, the actions, events and statistics. Hands back the server's reply
/// as JSON.
struct SystemAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "System"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the system pages', by its WebSocket name.
    @Parameter(title: "Command")
    var command: String

    /// The command's fields, as JSON.
    @Parameter(title: "Data")
    var dataJSON: String

    init() {}

    init(serverId: String, command: DashboardServerCommand, dataJSON: String) {
        self.serverId = serverId
        self.command = command.rawValue
        self.dataJSON = dataJSON
    }

    /// Only the system pages' commands are sent from here.
    static let commands: [DashboardServerCommand] = [
        .serverConfiguration,
        .systemLog,
        .network,
        .networkURLs,
        .hardwareInfo,
        .supervisorAPI,
        .databaseUsage,
        .backupInfo,
        .generateBackup,
        .analytics,
        .setAnalyticsPreferences,
        .assistPipelines,
        .exposedEntities,
        .lovelaceDashboards,
        .panels,
        .services,
        .executeScript,
        .statisticIds,
        .validateStatistics,
        .integrationSetupInfo,
        .fireEvent,
        .debugConversation,
        .updateCoreConfiguration,
    ]

    /// The parts of the Supervisor's API the pages read (the panels kit's `SupervisorEndpoint`),
    /// and only by reading them.
    static let supervisorEndpoints: Set<String> = [
        "/host/info", "/os/info", "/hardware/info", "/supervisor/info", "/info",
    ]

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard commands.contains(command) else {
            return false
        }
        if command == .updateCoreConfiguration {
            // Only the home's name is changed from the pages.
            return Set(fields.keys) == ["location_name"]
        }
        if command == .supervisorAPI {
            return (fields["endpoint"] as? String).map(supervisorEndpoints.contains) == true
                && (fields["method"] as? String) == "get"
        }
        return true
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
