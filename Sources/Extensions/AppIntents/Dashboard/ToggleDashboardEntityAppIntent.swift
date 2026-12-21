import AppIntents
import Foundation
import Shared

/// Does what tapping an entity on a dashboard does: its domain's main action, which for most is
/// a toggle (a lock locks or unlocks, a cover opens or closes, a scene runs).
///
/// The state is handed in rather than read: the dashboard that was tapped already knows it, and
/// a tap should not wait on a round trip to find out.
struct ToggleDashboardEntityAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Toggle dashboard entity"
    static var isDiscoverable: Bool = false

    private static let fallback = (domain: "homeassistant", service: "toggle")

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
        let entityDomain = entityId.split(separator: ".").first.map(String.init) ?? ""
        let action = Domain(rawValue: entityDomain).flatMap { domain in
            domain.mainAction(state: state).map { (domain: domain.serviceDomain, service: $0.rawValue) }
        }
        // A domain with no main action of its own is asked to toggle, whatever that means for it.
        try await AppIntentServerAPI.performAction(
            on: server(),
            domain: action?.domain ?? Self.fallback.domain,
            service: action?.service ?? Self.fallback.service,
            target: ["entity_id": entityId],
            data: [:]
        )
        return .result()
    }
}
