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
        let action = Self.action(entityId: entityId, state: state)
        try await AppIntentServerAPI.performAction(
            on: server(),
            domain: action.domain,
            service: action.service,
            target: ["entity_id": entityId],
            data: [:]
        )
        return .result()
    }

    /// The action a tap on an entity in `state` performs: its domain's main action, or else the
    /// side of its on/off pair the state calls for (a lock, which has no toggle, unlocks when
    /// locked and locks otherwise). A domain with neither is asked to toggle, whatever that means
    /// for it.
    static func action(entityId: String, state: String) -> (domain: String, service: String) {
        let entityDomain = entityId.split(separator: ".").first.map(String.init) ?? ""
        guard let domain = Domain(rawValue: entityDomain) else {
            return fallback
        }
        let service = domain.mainAction(state: state) ?? (state.isEmpty ? nil : domain.toggleService(state: state))
        return service.map { (domain: domain.serviceDomain, service: $0.rawValue) } ?? fallback
    }
}
