import AppIntents
import Foundation
import Shared

/// Reads a folder of the media a player or the server offers, or where a piece of it can be
/// fetched from, as the media browser does. Hands back the server's reply as JSON.
struct BrowseMediaAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Browse media"
    static var isDiscoverable: Bool = false

    /// No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the media browser's, by its WebSocket name.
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

    /// Only the media browser's commands are sent from here.
    private static let commands: [DashboardServerCommand] = [
        .browseMediaPlayer,
        .browseMediaSource,
        .resolveMediaSource,
    ]

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let command = DashboardServerCommand(rawValue: command), Self.commands.contains(command),
              let data = dataJSON.data(using: .utf8),
              let fields = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return try await .result(value: AppIntentServerAPI.reply(to: command, on: server(), data: fields))
    }
}
