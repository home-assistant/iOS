import AppIntents
import Foundation
import Shared

/// Reads the states a set of entities went through over a stretch of time, as JSON: the server's
/// compact history, without attributes. What the history page draws.
struct GetHistoryPeriodAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get history of a period"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Entity IDs")
    var entityIds: [String]

    @Parameter(title: "Start")
    var start: Date

    @Parameter(title: "End")
    var end: Date

    init() {}

    init(serverId: String, entityIds: [String], start: Date, end: Date) {
        self.serverId = serverId
        self.entityIds = entityIds
        self.start = start
        self.end = end
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let formatter = ISO8601DateFormatter()
        return try await .result(value: AppIntentServerAPI.reply(
            to: .history,
            on: server(),
            data: [
                "start_time": formatter.string(from: start),
                "end_time": formatter.string(from: end),
                "entity_ids": entityIds,
                "minimal_response": true,
                "no_attributes": true,
            ]
        ))
    }
}
