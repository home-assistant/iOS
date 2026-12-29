import AppIntents
import Foundation
import Shared

/// Reads what the registries' editors and the device, entity, helper and integration pages show, or
/// asks the server for the change they make: an area, a label, a person, a zone, a user, a device,
/// an entity, an integration's entry, a helper. Hands back the server's reply as JSON.
///
/// What it is sent is never logged from here: some of it is a password or a client secret.
struct RegistriesAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Registries"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the registries' pages', by its WebSocket name.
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

    /// Only the registries' pages' commands are sent from here.
    static let commands: Set<DashboardServerCommand> = [
        // An entity's settings, and Home Assistant's own zone.
        .entityRegistryEntry, .updateEntityRegistryEntry, .removeEntityRegistryEntry, .automaticEntityIds,
        .updateCoreConfiguration,
        .createArea, .updateArea, .deleteArea, .reorderAreas, .createFloor, .updateFloor, .deleteFloor,
        .reorderFloors, .createLabel, .updateLabel, .deleteLabel, .createCategory, .updateCategory, .deleteCategory,
        .createTag, .updateTag, .deleteTag, .createPerson, .updatePerson, .deletePerson, .createZone, .updateZone,
        .deleteZone, .createUser, .updateUser, .deleteUser, .createCredentials, .adminChangePassword,
        .adminChangeUsername, .updateDevice, .removeDevice, .linkedDevices, .deviceTriggers, .deviceConditions,
        .deviceActions, .exposeEntity, .configEntry, .updateConfigEntry, .disableConfigEntry, .subentries,
        .updateSubentry, .deleteSubentry, .diagnosticsHandlers, .diagnosticsHandler, .signPath, .manifest, .logInfo,
        .setIntegrationLogLevel, .applicationCredentials, .applicationCredentialsConfig,
        .applicationCredentialsConfigEntry, .createApplicationCredential, .deleteApplicationCredential,
        .inputBooleans, .createInputBoolean, .updateInputBoolean, .deleteInputBoolean, .inputButtons,
        .createInputButton, .updateInputButton, .deleteInputButton, .inputTexts, .createInputText, .updateInputText,
        .deleteInputText, .inputNumbers, .createInputNumber, .updateInputNumber, .deleteInputNumber, .inputDatetimes,
        .createInputDatetime, .updateInputDatetime, .deleteInputDatetime, .inputSelects, .createInputSelect,
        .updateInputSelect, .deleteInputSelect, .counters, .createCounter, .updateCounter, .deleteCounter, .timers,
        .createTimer, .updateTimer, .deleteTimer, .schedules, .createSchedule, .updateSchedule, .deleteSchedule,
        .deleteImage,
    ]

    /// The commands whose fields carry a password or a client secret, which are in no log.
    static let secretCommands: Set<DashboardServerCommand> = [
        .createCredentials, .adminChangePassword, .createApplicationCredential,
    ]

    /// What of the server's own setup the zones' page changes: where Home Assistant's zone is.
    static let homeZoneFields: Set<String> = ["latitude", "longitude", "radius"]

    /// What the paths the pages have signed start with: an integration's diagnostics.
    static let diagnosticsPathPrefix = "/api/diagnostics/config_entry/"

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard commands.contains(command) else {
            return false
        }
        if command == .updateCoreConfiguration {
            // Only where the home is and how far it reaches are changed from the pages.
            return Set(fields.keys) == homeZoneFields
        }
        if command == .signPath {
            // Only a diagnostics download is signed: of an entry, or of one of its devices.
            return Set(fields.keys) == ["path"] && (fields["path"] as? String).map(isDiagnosticsPath) == true
        }
        return true
    }

    /// Whether a path is the diagnostics of an integration's entry, or of one of its devices:
    /// `/api/diagnostics/config_entry/<entry id>[/device/<device id>]`.
    static func isDiagnosticsPath(_ path: String) -> Bool {
        guard path.hasPrefix(diagnosticsPathPrefix) else {
            return false
        }
        let rest = path.dropFirst(diagnosticsPathPrefix.count).split(separator: "/", omittingEmptySubsequences: false)
        let isId: (Substring) -> Bool = { id in
            !id.isEmpty && id.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }
        }
        switch rest.count {
        case 1: return isId(rest[0])
        case 3: return isId(rest[0]) && rest[1] == "device" && isId(rest[2])
        default: return false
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
