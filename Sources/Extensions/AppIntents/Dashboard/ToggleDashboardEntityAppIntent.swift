import AppIntents
import Foundation
import Shared

/// Does what a dashboard's "toggle" action does to an entity: a light turns on or off, a lock locks
/// or unlocks, a cover opens or closes, an automation is enabled or disabled, a scene runs.
///
/// The state is handed in rather than read: the dashboard that was tapped already knows it, and
/// a tap should not wait on a round trip to find out.
struct ToggleDashboardEntityAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Toggle dashboard entity"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Entity ID")
    var entityId: String

    /// The state the entity is in, which decides which way it goes.
    @Parameter(title: "State")
    var state: String

    init() {}

    init(serverId: String, entityId: String, state: String) {
        self.serverId = serverId
        self.entityId = entityId
        self.state = state
    }

    func perform() async throws -> some IntentResult {
        let action = Domain.toggleAction(entityId: entityId, state: state)
        try await AppIntentServerAPI.performAction(
            on: server(),
            domain: action.domain,
            service: action.service,
            target: ["entity_id": entityId],
            data: [:]
        )
        return .result()
    }
}
