import AppIntents
import Foundation
import Shared

/// Reads what a set of entities did over the last hours, as the server's logbook tells it, as
/// JSON.
struct GetLogbookAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get logbook"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Entity IDs")
    var entityIds: [String]

    /// How far back to read.
    @Parameter(title: "Hours")
    var hours: Int

    init() {}

    init(serverId: String, entityIds: [String], hours: Int) {
        self.serverId = serverId
        self.entityIds = entityIds
        self.hours = hours
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let start = Date().addingTimeInterval(-Double(max(hours, 1)) * 3600)
        return try await .result(value: AppIntentServerAPI.reply(
            to: .logbook,
            on: server(),
            data: [
                "start_time": ISO8601DateFormatter().string(from: start),
                "entity_ids": entityIds,
            ]
        ))
    }
}
