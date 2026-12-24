import AppIntents
import Foundation
import Shared

/// Reads what the automation, script and scene editors, the traces and the blueprints show, or
/// asks the server to do what they offer: check what is written, list what a device offers and the
/// runs the server remembers, import, keep and delete a blueprint, run an automation, a script, a
/// scene or the actions being written. Hands back the server's reply as JSON.
///
/// What it is sent is never logged from here: a trigger can hold a webhook's id, which is a secret.
struct AutomationsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Automations"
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

    init(serverId: String, command: DashboardServerCommand, dataJSON: String) {
        self.serverId = serverId
        self.command = command.rawValue
        self.dataJSON = dataJSON
    }

    /// Only the editors', the traces' and the blueprints' commands are sent from here.
    static let commands: Set<DashboardServerCommand> = [
        .automationConfiguration, .scriptConfiguration, .validateConfig, .testCondition,
        .deviceTriggers, .deviceConditions, .deviceActions, .deviceTriggerCapabilities,
        .deviceConditionCapabilities, .deviceActionCapabilities, .traces, .trace, .traceContexts,
        .blueprints, .importBlueprint, .saveBlueprint, .deleteBlueprint, .substituteBlueprint,
        .callService, .executeScript,
    ]

    /// What an action is performed with: its domain, its name and its data, and nothing else.
    static let serviceFields: Set<String> = ["domain", "service", "service_data"]

    /// What actions are run with as they are written: the actions, and nothing else.
    static let scriptFields: Set<String> = ["sequence"]

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard commands.contains(command) else {
            return false
        }
        if command == .callService {
            // Only what the editors perform themselves: an automation, a script, a scene.
            guard Set(fields.keys) == serviceFields, let domain = fields["domain"] as? String,
                  let service = fields["service"] as? String, fields["service_data"] is [String: Any] else {
                return false
            }
            return AutomationsService.allows(domain: domain, service: service)
        }
        if command == .executeScript {
            return Set(fields.keys) == scriptFields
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
