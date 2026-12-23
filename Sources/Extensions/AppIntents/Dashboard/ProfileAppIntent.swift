import AppIntents
import Foundation
import Shared

/// Reads or changes what the user's profile shows, as the profile does: who they are, their name
/// and picture, what the frontend keeps for them, the themes and dashboards to pick from, their
/// password, sessions, access tokens and multi-factor authentication modules. Hands back the server's reply as JSON.
struct ProfileAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Profile"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the profile's, by its WebSocket name.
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

    /// Only the profile's commands are sent from here.
    private static let commands: [DashboardServerCommand] = [
        .currentUser,
        .frontendUserData,
        .setFrontendUserData,
        .themes,
        .panels,
        .lovelaceDashboards,
        .refreshTokens,
        .deleteRefreshToken,
        .deleteAllRefreshTokens,
        .setRefreshTokenExpiry,
        .createLongLivedAccessToken,
        .changePassword,
        .deposeMFA,
        .updateOwnProfile,
    ]

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard commands.contains(command) else {
            return false
        }
        return command != .updateOwnProfile || OwnProfileField.allows(fields)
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
