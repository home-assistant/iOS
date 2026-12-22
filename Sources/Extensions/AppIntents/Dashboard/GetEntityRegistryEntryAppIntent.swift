import AppIntents
import Foundation
import Shared

/// Reads one entity's entry in the server's entity registry, in full, as JSON.
struct GetEntityRegistryEntryAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get entity registry entry"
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
            to: .entityRegistryEntry,
            on: server(),
            data: ["entity_id": entityId]
        ))
    }
}
