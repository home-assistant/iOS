import AppIntents
import Foundation
import Shared

/// Reads the ids a set of entities would have if nobody had changed them, as JSON: what an
/// entity's id is restored to.
struct GetAutomaticEntityIdsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get automatic entity IDs"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Entity IDs")
    var entityIds: [String]

    init() {}

    init(serverId: String, entityIds: [String]) {
        self.serverId = serverId
        self.entityIds = entityIds
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(
            to: .automaticEntityIds,
            on: server(),
            data: ["entity_ids": entityIds]
        ))
    }
}
