import AppIntents
import Foundation
import Shared

/// Reads the ids of every entity of a server, in the order the server holds their states, as a
/// JSON list. It is the order the frontend lists entities in.
struct GetEntityOrderAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get entity order"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    init() {}

    init(serverId: String) {
        self.serverId = serverId
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.entityOrder(on: server()))
    }
}
