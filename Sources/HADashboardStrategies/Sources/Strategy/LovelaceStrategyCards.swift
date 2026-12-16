import Foundation
import HADashboardKit

/// The card configurations several strategies build the same way.
enum LovelaceStrategyCards {
    /// The tile an area or summary view shows for an entity, with the one control that suits it:
    /// the frontend's `computeAreaTileCardConfig`. A camera gets its picture instead of a tile.
    static func areaTile(
        for entityId: String,
        in hass: HomeAssistantSnapshot,
        includesFeature: Bool = true
    ) -> LovelaceValue {
        if DashboardEntityState.domain(of: entityId) == "camera" {
            return camera(entityId)
        }
        let feature = includesFeature
            ? hass.states[entityId].flatMap(LovelaceCardFeatureSupport.featureType(for:))
            : nil
        return [
            "type": "tile",
            "entity": .string(entityId),
            "features": feature.map { LovelaceValue.array([["type": .string($0)]]) } ?? .null,
        ]
    }

    /// The card for a favorite: the frontend's `computeFavoriteCardConfig`.
    static func favorite(_ entityId: String) -> LovelaceValue {
        if DashboardEntityState.domain(of: entityId) == "camera" {
            return camera(entityId)
        }
        return [
            "type": "tile",
            "entity": .string(entityId),
            // Favorites come from all over the home, so the tile names the area.
            "state_content": ["state", "area_name"],
            "show_entity_picture": true,
        ]
    }

    /// How many tile-sized slots a favorite takes: a camera's picture takes two.
    static func favoriteSize(_ entityId: String) -> Int {
        DashboardEntityState.domain(of: entityId) == "camera" ? 2 : 1
    }

    private static func camera(_ entityId: String) -> LovelaceValue {
        [
            "type": "picture-entity",
            "entity": .string(entityId),
            "show_state": false,
            "show_name": false,
            "grid_options": ["columns": 6, "rows": 2],
        ]
    }

    /// `LARGE_SCREEN_CONDITION`: the view has room for two columns or more.
    static let largeScreenCondition: LovelaceValue = ["condition": "view_columns", "min": 2]
    /// `SMALL_SCREEN_CONDITION`: the view is one column wide, as on a phone.
    static let smallScreenCondition: LovelaceValue = ["condition": "view_columns", "max": 1]
}
