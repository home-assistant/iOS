import Foundation

/// An action waiting for a yes: what it would do, and what its configuration says to ask.
public struct DashboardConfirmationRequest: Equatable {
    /// What runs once confirmed.
    public let action: HADashboardAction
    /// The card's entity, for the actions that are about "this entity".
    public let entityId: String?
    public let confirmation: HADashboardActionConfirmation
    /// What was tapped, for an action that goes somewhere.
    public let origin: DashboardNavigationOrigin

    public init(
        action: HADashboardAction,
        entityId: String?,
        confirmation: HADashboardActionConfirmation,
        origin: DashboardNavigationOrigin = .card
    ) {
        self.action = action
        self.entityId = entityId
        self.confirmation = confirmation
        self.origin = origin
    }

    /// What the action is called in the question the frontend asks when the configuration gives
    /// none of its own: the action it performs, or the kind of action it is.
    public var actionName: String {
        switch action.unconfirmed {
        case let .performAction(call): "\(call.domain).\(call.service)"
        case .toggle: "toggle"
        case .moreInfo: "more-info"
        case .navigate: "navigate"
        case .url: "url"
        case .assist: "assist"
        case .fireDomEvent: "fire-dom-event"
        case let .unknown(name): name
        case .none, .confirmed: "none"
        }
    }
}
