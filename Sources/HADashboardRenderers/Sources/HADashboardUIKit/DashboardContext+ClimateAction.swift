import HAKit
import SwiftUI

extension DashboardContext {
    /// What a thermostat is doing ("Heating", "Idle"), or its mode when it does not say: the label
    /// over the frontend's climate dial, on the card and in the details alike.
    func climateActionText(_ climate: ClimateControlState) -> String {
        climate.hvacAction.map(strings.hvacActionName) ?? strings.hvacModeName(climate.hvacMode)
    }

    /// The colour of what a thermostat is doing, which is its mode's and tints the dial's glow.
    /// `nil` while it does nothing, or is switched off.
    func climateActionColor(_ climate: ClimateControlState, of entity: HAEntity?) -> Color? {
        guard let entity, let action = climate.hvacAction.flatMap(HvacAction.init(rawValue:)), action.isWorking,
              EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state) else {
            return nil
        }
        return EntityStateColor.properties(entityId: entity.entityId, state: action.mode, attributes: [:])?
            .lazy.compactMap { FrontendColors(rawValue: $0)?.color }.first
    }
}
