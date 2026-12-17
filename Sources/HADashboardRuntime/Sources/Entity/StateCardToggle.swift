import Foundation
import HAKit

/// Whether the row of an entity, in its details or among a group's members, has a control that
/// turns it on and off, and how that control stands: the frontend's `stateCardType` and
/// `ha-entity-toggle`.
public struct StateCardToggle: Equatable, Sendable {
    public let isOn: Bool
    /// The entity cannot say what state it is in, so on and off both stay within reach.
    public let isAssumed: Bool
    /// `false` for an entity whose state is "unknown".
    public let isStateKnown: Bool

    public init(isOn: Bool, isAssumed: Bool = false, isStateKnown: Bool = true) {
        self.isOn = isOn
        self.isAssumed = isAssumed
        self.isStateKnown = isStateKnown
    }

    /// The domains whose row is a toggle: the ones that can be turned on and off and have no
    /// state card of their own in the frontend (`DOMAINS_WITH_CARD`).
    static let domains: Set<Domain> = [
        .automation, .remote, .group, .inputBoolean, .switch, .light, .fan, .siren, .camera,
    ]

    private static let offStates: Set<String> = ["off", "closed", "locked"]

    /// The toggle of an entity's row, `nil` when the row says the entity's state instead: an
    /// entity that cannot be reached, or of a kind that is not turned on and off.
    ///
    /// - Parameter member: the state of a member of a group, by its id.
    public init?(entity: HAEntity, member: (String) -> HAEntity? = { _ in nil }) {
        let state = entity.state
        guard EntityActivityState(rawValue: state) != .unavailable,
              let domain = Domain(entityId: entity.entityId), Self.domains.contains(domain),
              entity.attributes.dictionary["control"] as? String != "hidden" else {
            return nil
        }
        if domain == .group {
            // A group is toggled when something in it can be, and it is itself on or off.
            let members = entity.attributes.dictionary["entity_id"] as? [String] ?? []
            let canToggleAMember = members.contains { entityId in
                member(entityId) != nil && Domain(entityId: entityId).map { Self.domains.contains($0) } == true
            }
            guard canToggleAMember, state == "on" || state == "off" else {
                return nil
            }
        }
        let isStateKnown = EntityActivityState(rawValue: state) != .unknown
        self.init(
            isOn: isStateKnown && !Self.offStates.contains(state),
            isAssumed: entity.attributes.dictionary["assumed_state"] as? Bool == true,
            isStateKnown: isStateKnown
        )
    }
}
