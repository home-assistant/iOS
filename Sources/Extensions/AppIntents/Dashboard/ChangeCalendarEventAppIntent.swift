import AppIntents
import Foundation
import Shared

/// Adds, changes or removes an event of a calendar, as the calendar page's editor does. Hands
/// back the server's reply as JSON.
struct ChangeCalendarEventAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Change calendar event"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the calendar's event commands, by its WebSocket name.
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

    /// Only the calendar's event commands are sent from here.
    private static let commands: [DashboardServerCommand] = [
        .createCalendarEvent,
        .updateCalendarEvent,
        .deleteCalendarEvent,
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
