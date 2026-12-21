import AppIntents
import Foundation
import Shared

/// Reads the server's themes, as JSON: each theme's variables and modes, and the themes everyone
/// gets in light and dark mode.
struct GetThemesAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get themes"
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
        try await .result(value: AppIntentServerAPI.reply(to: .themes, on: server()))
    }
}
