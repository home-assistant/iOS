import AppIntents
import Foundation
import Shared

/// Reads what the editors around the home dashboard show (what the frontend keeps for everyone
/// about the home and its summaries, the pages a shortcut can lead to), or asks the server to save what they
/// changed. Hands back the server's reply as JSON.
struct HomeEditingAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Home editing"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the editors', by its WebSocket name.
    @Parameter(title: "Command")
    var command: String

    /// The command's fields, as JSON.
    @Parameter(title: "Data")
    var dataJSON: String

    init() {}

    /// Only the editors' commands are sent from here.
    static let commands: Set<DashboardServerCommand> = [
        .frontendSystemData, .setFrontendSystemData, .panels, .dashboardConfiguration, .supervisorAPI,
    ]

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        commands.contains(command) && HomeEditingRequestField.allows(command, fields: fields)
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
