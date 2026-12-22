import AppIntents
import Foundation
import Shared

/// Reads who the app is signed in as on a server, as JSON.
struct GetCurrentUserAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get current user"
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
        try await .result(value: AppIntentServerAPI.reply(to: .currentUser, on: server()))
    }
}
