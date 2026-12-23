import AppIntents
import Foundation
import Shared

/// Reads the icons a server's integrations give their own entities, as JSON.
struct GetEntityIconsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get entity icons"
    static var isDiscoverable: Bool = false

    /// The kind of icons asked for: the ones entities are drawn with.
    private static let category = "entity"

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    init() {}

    init(serverId: String) {
        self.serverId = serverId
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(to: .icons, on: server(), data: ["category": Self.category]))
    }
}
