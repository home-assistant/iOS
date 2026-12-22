import AppIntents
import Foundation
import Shared

/// Reads what the frontend saved for the user under a key (their favorites, hidden entities,
/// shortcuts), as JSON.
struct GetFrontendSystemDataAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get frontend system data"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The key the frontend keeps the data under, such as `home`.
    @Parameter(title: "Key")
    var key: String

    init() {}

    init(serverId: String, key: String) {
        self.serverId = serverId
        self.key = key
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(to: .frontendSystemData, on: server(), data: ["key": key]))
    }
}
