import HAKit
import SwiftUI

extension DashboardEntityPresenter {
    /// The colour of an entity in the state it is in, as the design system's theme has it: the
    /// frontend's `--tile-color`.
    ///
    /// - Parameter override: a colour the card's configuration names. It only shows while the
    ///   entity is active.
    public func color(entity: HAEntity?, override: String? = nil) -> Color {
        Self.color(themedColor(entity: entity, override: override))
    }

    /// The colour of an entity as if it were in another state: the frontend's
    /// `stateColorCss(stateObj, state)`.
    func color(entity: HAEntity, inState state: String) -> Color {
        Self.color(themedColor(entity: entity, inState: state))
    }

    /// The colour of an entity, drawn at rest in its colour in another state: what the position
    /// features use, so a closed cover's slider is not grey.
    func color(entity: HAEntity, inactiveAs state: String) -> Color {
        Self.color(themedColor(entity: entity, inactiveAs: state))
    }

    /// The colour of an `entity` badge: what is active and has no colour of its own is in the
    /// theme's primary colour.
    public func entityBadgeColor(entity: HAEntity, override: String?) -> Color {
        Self.color(themedEntityBadgeColor(entity: entity, override: override))
    }

    /// The colour of an entity's icon on the row that names it, as bright as the entity is: the
    /// frontend's `state-badge`.
    func badgeColor(entity: HAEntity) -> Color {
        Self.color(themedBadgeColor(entity: entity)).dimmed(by: EntityIconBrightness.factor(of: entity))
    }

    /// The same for an entity the server may not know, whose icon stands for no state.
    func badgeColor(entity: HAEntity?) -> Color {
        guard let entity else {
            return FrontendColors.stateIconColor.color
        }
        return badgeColor(entity: entity)
    }

    /// Reads a colour in the runtime's terms top to bottom, stopping at the first thing the
    /// theme has.
    static func color(_ themed: DashboardEntityColor) -> Color {
        let fallback = FrontendColors(rawValue: themed.fallback.rawValue) ?? .stateInactiveColor
        if let named = DashboardColor.color(named: themed.configuredName) {
            return themed.isActive ? named : fallback.color
        }
        if let color = LightDisplayColor.color(rgb: themed.lightRGB) {
            return color
        }
        return themed.themeVariables.lazy.compactMap { FrontendColors(rawValue: $0)?.color }.first ?? fallback.color
    }
}
