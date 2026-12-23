import AppIntents
import Foundation
import Shared

/// Reads what the settings' pages about the home's registries show: areas, floors, devices and
/// entities, the integrations' entries, labels, categories, tags, people, zones and users, what
/// an item has to do with, and how an automation or a script was written. Hands back the server's
/// reply as JSON.
struct ConfigPanelAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Settings pages"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the settings pages', by its WebSocket name.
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

    /// Only the settings pages' commands are sent from here, and none of them changes anything.
    static let commands: Set<DashboardServerCommand> = [
        .areaRegistry,
        .floorRegistry,
        .deviceRegistry,
        .fullEntityRegistry,
        .configEntries,
        .labelRegistry,
        .categoryRegistry,
        .tags,
        .persons,
        .zones,
        .users,
        .related,
        .automationConfiguration,
        .scriptConfiguration,
        // The integrations' names and how each is set up, for the list of those to add.
        .integrationDescriptions,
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
