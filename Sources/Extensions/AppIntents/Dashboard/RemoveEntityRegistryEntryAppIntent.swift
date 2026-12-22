import AppIntents
import Foundation
import Shared

/// Removes one entity's entry from the server's entity registry, which is how an entity its
/// integration no longer provides is deleted. Hands back the server's reply as JSON.
struct RemoveEntityRegistryEntryAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Remove entity registry entry"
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
            to: .removeEntityRegistryEntry,
            on: server(),
            data: ["entity_id": entityId]
        ))
    }
}
