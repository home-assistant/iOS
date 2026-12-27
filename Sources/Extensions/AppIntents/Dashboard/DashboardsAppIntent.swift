import AppIntents
import Foundation
import Shared

/// Reads what the dashboards' settings, their resources, the energy configuration and the
/// profile's sheets show, or asks the server for the change they make: a dashboard made, renamed
/// or deleted, a resource, the energy sources, the user's sidebar, a multi-factor authentication
/// module set up. Hands back the server's reply as JSON.
///
/// What it is sent is never logged from here: some of it is a whole dashboard, or the code of an
/// authentication module.
struct DashboardsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Dashboards"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the dashboards' pages', by its WebSocket name.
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

    /// Only the dashboards' pages' commands are sent from here.
    static let commands: Set<DashboardServerCommand> = [
        // The dashboards and the panels.
        .lovelaceDashboards, .panels, .createLovelaceDashboard, .updateLovelaceDashboard, .deleteLovelaceDashboard,
        .dashboardConfiguration, .saveDashboardConfiguration, .deleteDashboardConfiguration, .updatePanel,
        .frontendSystemData, .setFrontendSystemData,
        // Their resources.
        .lovelaceInfo, .lovelaceResources, .createLovelaceResource, .updateLovelaceResource,
        .deleteLovelaceResource,
        // The user's sidebar and multi-factor authentication.
        .frontendUserData, .setFrontendUserData, .setupMFA,
        // The energy configuration.
        .energyPreferences, .saveEnergyPreferences, .energyInfo, .validateEnergy, .statisticIds, .statisticsMetadata,
        .configEntries,
    ]

    /// The commands whose fields are in no log: a whole dashboard, and what is typed to set up a
    /// multi-factor authentication module.
    static let unloggedCommands: Set<DashboardServerCommand> = [.saveDashboardConfiguration, .setupMFA]

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        commands.contains(command) && DashboardsRequestField.allows(command, fields: fields)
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
