import AppIntents
import Foundation
import Shared

/// Reads the repairs a server lists, as JSON.
struct GetRepairsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get repairs"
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
        try await .result(value: AppIntentServerAPI.reply(to: .repairs, on: server()))
    }
}
