import AppIntents
import Foundation
import Shared

/// Reads a server's entity registry in the reduced form dashboards are drawn from, as JSON.
struct GetEntityRegistryAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get entity registry"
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
        try await .result(value: AppIntentServerAPI.reply(to: .entityRegistry, on: server()))
    }
}
