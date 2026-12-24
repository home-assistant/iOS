import AppIntents
import Foundation
import Shared

/// Reads the icons a server's integrations give each kind of entity (a door sensor open or closed, a
/// battery at each level), as JSON. The icons they give their own entities are
/// ``GetEntityIconsAppIntent``'s.
struct GetEntityComponentIconsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get entity component icons"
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
        try await .result(value: AppIntentServerAPI.reply(
            to: .icons,
            on: server(),
            data: ["category": "entity_component"]
        ))
    }
}
