import AppIntents
import Foundation
import Shared

/// Reads what happened over a stretch of time, as the server's logbook tells it, as JSON: for a
/// set of entities, or for the whole home when none is named. What the logbook page lists.
struct GetLogbookPeriodAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get logbook of a period"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// Empty for everything that happened.
    @Parameter(title: "Entity IDs")
    var entityIds: [String]

    @Parameter(title: "Start")
    var start: Date

    @Parameter(title: "End")
    var end: Date

    /// Only what was done in one context: everything one action, automation or script did.
    @Parameter(title: "Context ID")
    var contextId: String?

    init() {}

    init(serverId: String, entityIds: [String], start: Date, end: Date, contextId: String? = nil) {
        self.serverId = serverId
        self.entityIds = entityIds
        self.start = start
        self.end = end
        self.contextId = contextId
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let formatter = ISO8601DateFormatter()
        var data: [String: Any] = [
            "start_time": formatter.string(from: start),
            "end_time": formatter.string(from: end),
        ]
        if !entityIds.isEmpty {
            data["entity_ids"] = entityIds
        }
        if let contextId {
            data["context_id"] = contextId
        }
        return try await .result(value: AppIntentServerAPI.reply(to: .logbook, on: server(), data: data))
    }
}
