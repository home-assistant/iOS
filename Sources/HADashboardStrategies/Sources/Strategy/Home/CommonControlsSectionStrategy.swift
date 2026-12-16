import Foundation
import HADashboardKit

/// Generates the favorites section: the entities the user pinned, then the ones the usage
/// prediction integration expects them to want. A port of the frontend's
/// `common-controls-section-strategy`.
enum CommonControlsSectionStrategy {
    /// The section, and whether the strategy asked for it to be left out (it is empty and
    /// `hideEmpty` is set).
    struct Result {
        let section: HADashboardValue
        let isDisabled: Bool
    }

    static func generate(
        limit: Int,
        includedEntities: [String],
        hideEmpty: Bool,
        heading: HADashboardValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> Result {
        let included = includedEntities.filter { hass.states[$0] != nil }
        func section(_ cards: [HADashboardValue]) -> HADashboardValue {
            ["type": "grid", "cards": .array([heading] + cards)]
        }

        // Pinned entities always show. Predictions only fill the slots they leave free.
        let freeSlots = limit - included.reduce(0) { $0 + HADashboardStrategyCards.favoriteSize($1) }
        let isPredictionLoaded = hass.components.contains("usage_prediction")

        if !included.isEmpty, freeSlots <= 0 || !isPredictionLoaded {
            return Result(section: section(included.map(HADashboardStrategyCards.favorite)), isDisabled: false)
        }
        guard isPredictionLoaded else {
            let message: HADashboardValue = ["type": "markdown", "content": .string(strings.commonControlsNotLoaded)]
            return Result(section: section([message]), isDisabled: hideEmpty)
        }

        let predicted = (hass.predictedCommonControls ?? []).filter { entityId in
            hass.states[entityId] != nil && hass.entities[entityId]?.isHidden != true && !included.contains(entityId)
        }
        // The limit counts tile-sized slots, and a camera takes two of them.
        var fitted: [String] = []
        var size = 0
        for entityId in predicted {
            let entitySize = HADashboardStrategyCards.favoriteSize(entityId)
            if size + entitySize > freeSlots {
                continue
            }
            fitted.append(entityId)
            size += entitySize
        }

        let entities = included + fitted
        guard !entities.isEmpty else {
            let message: HADashboardValue = ["type": "markdown", "content": .string(strings.commonControlsNoData)]
            return Result(section: section([message]), isDisabled: hideEmpty)
        }
        return Result(section: section(entities.map(HADashboardStrategyCards.favorite)), isDisabled: false)
    }
}
