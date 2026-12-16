import Foundation
import HADashboardKit

/// Which control a tile gets for an entity, from what the entity supports: the feature checks of
/// the frontend's `computeAreaTileCardConfig`.
enum HADashboardCardFeatureSupport {
    private static let brightnessColorModes: Set<String> = [
        "brightness", "color_temp", "hs", "xy", "rgb", "rgbw", "rgbww", "white",
    ]

    private enum CoverFeature {
        static let open = 1
        static let close = 2
    }

    private enum ClimateFeature {
        static let targetTemperature = 1
        static let targetTemperatureRange = 2
    }

    private enum WaterHeaterFeature {
        static let targetTemperature = 1
    }

    private enum FanFeature {
        static let setSpeed = 1
    }

    /// The first feature the entity supports, in the frontend's order of preference. `nil` when it
    /// supports none, which leaves a plain tile.
    static func featureType(for state: DashboardEntityState) -> String? {
        switch state.domain {
        case "light":
            let modes = state.attributes["supported_color_modes"]?.stringArrayValue ?? []
            return modes.contains(where: brightnessColorModes.contains) ? "light-brightness" : nil
        case "cover":
            let supported = state.supportsFeature(CoverFeature.open) || state.supportsFeature(CoverFeature.close)
            return supported ? "cover-open-close" : nil
        case "climate":
            let supported = state.supportsFeature(ClimateFeature.targetTemperature)
                || state.supportsFeature(ClimateFeature.targetTemperatureRange)
            return supported ? "target-temperature" : nil
        case "water_heater":
            return state.supportsFeature(WaterHeaterFeature.targetTemperature) ? "target-temperature" : nil
        case "fan":
            return state.supportsFeature(FanFeature.setSpeed) ? "fan-speed" : nil
        case "alarm_control_panel":
            return "alarm-modes"
        case "lock":
            return "lock-commands"
        default:
            return nil
        }
    }
}
