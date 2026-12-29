import AppIntents
import Foundation
import Shared

/// Reads what the voice assistants' pages show, or asks the server to do what they offer: make,
/// change, delete and prefer an Assist pipeline, list what one can be made of, the devices that
/// run Assist and the runs the server remembers, expose entities to an assistant or stop exposing
/// them. Hands back the server's reply as JSON.
///
/// Home Assistant Cloud's pages ask from here too: what is signed in and subscribed to, what is
/// switched on, the remote connection and the webhooks that go through it. Signing in is not sent
/// from here: an address and a password are no App Intent's parameters.
struct VoiceAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Voice assistants"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the pages', by its WebSocket name.
    @Parameter(title: "Command")
    var command: String

    /// The command's fields, as JSON. A `null` among them is sent as `null`.
    @Parameter(title: "Data")
    var dataJSON: String

    init() {}

    init(serverId: String, command: DashboardServerCommand, dataJSON: String) {
        self.serverId = serverId
        self.command = command.rawValue
        self.dataJSON = dataJSON
    }

    /// Only the voice assistants' pages' commands are sent from here.
    static let commands: Set<DashboardServerCommand> = [
        .assistPipelines, .createAssistPipeline, .updateAssistPipeline, .deleteAssistPipeline,
        .setPreferredAssistPipeline, .assistPipelineLanguages, .assistDevices, .assistPipelineRuns,
        .assistPipelineRun, .conversationAgents, .speechToTextEngines, .textToSpeechEngines, .textToSpeechVoices,
        .wakeWords, .exposedEntities, .exposeEntity, .exposesNewEntities, .setExposesNewEntities,
        .entityRegistryEntries, .cloudStatus,
        .cloudSubscription, .updateCloudPreferences, .connectCloudRemote, .disconnectCloudRemote, .createCloudhook,
        .deleteCloudhook, .removeCloudData, .cloudTextToSpeechInfo, .attemptCloudAutoLogin,
        .resendCloudAutoLoginConfirmation, .cancelCloudAutoLogin, .webhooks,
    ]

    /// What entities are exposed, or no longer exposed, with: to which assistants, which entities,
    /// and which of the two.
    static let exposeFields: Set<String> = ["assistants", "entity_ids", "should_expose"]

    /// What says whether an assistant is given the entities that are added from then on.
    static let exposeNewFields: Set<String> = ["assistant", "expose_new"]

    /// What names the webhook that is given an address through Cloud, or loses it.
    static let cloudhookFields: Set<String> = ["webhook_id"]

    /// What is switched on in Cloud. Only what changed is sent.
    static let cloudPreferenceFields: Set<String> = [
        "google_enabled", "alexa_enabled", "alexa_report_state", "google_report_state",
        "google_secure_devices_pin", "tts_default_voice", "remote_allow_remote_enable", "cloud_ice_servers_enabled",
    ]

    /// The fields a command that changes something is sent with, all of them and no other: a
    /// pipeline is written whole. Cloud's preferences are sent one or more at a time, out of these
    /// (``allows(_:fields:)``). `nil` for a command that only reads.
    static func fields(of command: DashboardServerCommand) -> Set<String>? {
        switch command {
        case .createAssistPipeline: AssistPipelineField.names
        case .updateAssistPipeline: AssistPipelineField.names.union([AssistPipelineField.pipelineId])
        case .deleteAssistPipeline, .setPreferredAssistPipeline: [AssistPipelineField.pipelineId]
        case .exposeEntity: exposeFields
        case .setExposesNewEntities: exposeNewFields
        case .updateCloudPreferences: cloudPreferenceFields
        case .createCloudhook, .deleteCloudhook: cloudhookFields
        case .connectCloudRemote, .disconnectCloudRemote, .removeCloudData, .attemptCloudAutoLogin,
             .resendCloudAutoLoginConfirmation, .cancelCloudAutoLogin: []
        default: nil
        }
    }

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard commands.contains(command) else {
            return false
        }
        guard let written = Self.fields(of: command) else {
            // Nothing that reads is sent anything that would make it a change.
            return !command.changesServer
        }
        let names = Set(fields.keys)
        if command == .updateCloudPreferences {
            return !names.isEmpty && names.isSubset(of: written)
        }
        return names == written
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
