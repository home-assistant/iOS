import HAKit
import SwiftUI

/// What the app knows about entities that a dashboard shows as it is told: which icon one has,
/// how its state reads, whether it counts as active.
///
/// The renderer decides how a card is put together. What an entity looks and reads like is the
/// app's to say, the same way everywhere it shows that entity, so it is handed in. The defaults
/// are plain, for previews and tests.
public struct DashboardEntityDescriber {
    /// The icon of an entity, from its own attributes, its integration or its domain and state.
    public var icon: (_ entity: HAEntity) -> MaterialDesignIcons = { _ in .helpCircleOutlineIcon }
    /// The icon of a domain, for an entity whose state is not known.
    public var domainIcon: (_ domain: Domain) -> MaterialDesignIcons = { _ in .helpCircleOutlineIcon }
    /// Whether a state of a domain counts as active: on, open, playing, heating.
    public var isActive: (_ domain: String, _ state: String) -> Bool = { _, state in
        !["off", "closed", "locked", "idle", "standby", "unavailable", "unknown", "disarmed", "docked"].contains(state)
    }

    /// The colour of an entity's icon when the theme has none for its state or its domain.
    public var iconColor: (_ domain: String, _ state: String, _ attributes: [String: Any]) -> Color = { _, _, _ in
        .haPrimary
    }

    /// An entity's state in words, with its unit and what its domain adds ("Heat · 21.5°").
    public var stateText: (_ entity: HAEntity) -> String = { entity in
        let state = entity.state.replacingOccurrences(of: "_", with: " ").leadingCapitalized
        if let unit = entity.attributes.dictionary["unit_of_measurement"] as? String, !unit.isEmpty {
            return "\(state) \(unit)"
        }
        return state
    }

    /// The name of one state of a domain, in the user's language.
    public var stateName: (_ state: String, _ domain: String) -> String = { state, _ in
        state.replacingOccurrences(of: "_", with: " ").leadingCapitalized
    }

    public init() {}
}
