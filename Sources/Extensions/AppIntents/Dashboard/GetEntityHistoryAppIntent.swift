import AppIntents
import Foundation
import Shared

/// Reads the states an entity went through over the last hours, as JSON: the server's compact
/// history, without attributes.
struct GetEntityHistoryAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get entity history"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Entity ID")
    var entityId: String

    /// How far back to read.
    @Parameter(title: "Hours")
    var hours: Int

    init() {}

    init(serverId: String, entityId: String, hours: Int) {
        self.serverId = serverId
        self.entityId = entityId
        self.hours = hours
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let start = Date().addingTimeInterval(-Double(max(hours, 1)) * 3600)
        return try await .result(value: AppIntentServerAPI.reply(
            to: .history,
            on: server(),
            data: [
                "start_time": ISO8601DateFormatter().string(from: start),
                "entity_ids": [entityId],
                "minimal_response": true,
                "no_attributes": true,
            ]
        ))
    }
}
