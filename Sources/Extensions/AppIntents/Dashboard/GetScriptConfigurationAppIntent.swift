import AppIntents
import Foundation
import Shared

/// Reads a script as it was written, as JSON: what it is for and what it asks for before it runs.
struct GetScriptConfigurationAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get script configuration"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Entity ID")
    var entityId: String

    init() {}

    init(serverId: String, entityId: String) {
        self.serverId = serverId
        self.entityId = entityId
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(
            to: .scriptConfiguration,
            on: server(),
            data: ["entity_id": entityId]
        ))
    }
}
