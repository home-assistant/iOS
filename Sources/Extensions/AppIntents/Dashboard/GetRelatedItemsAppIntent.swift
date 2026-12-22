import AppIntents
import Foundation
import Shared

/// Reads what an entity has to do with (its device, its area, the automations, scripts, scenes
/// and groups it is part of), as JSON.
struct GetRelatedItemsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get related items"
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
            to: .related,
            on: server(),
            data: ["item_type": "entity", "item_id": entityId]
        ))
    }
}
