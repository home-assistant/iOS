import Foundation

/// Entities as a server would send them, so the demo needs none.
enum DemoFixtures {
    /// A thermostat's attributes, as `JSONSerialization` reads them out of a state.
    static let thermostat: [String: Any] = [
        "hvac_modes": ["off", "heat", "cool", "heat_cool", "fan_only"],
        "hvac_action": "heating",
        "current_temperature": 19.5,
        "temperature": 21,
        "min_temp": 7,
        "max_temp": 28,
        "target_temp_step": 0.5,
        "fan_mode": "auto",
        "fan_modes": ["auto", "low", "medium_high"],
        "preset_mode": "eco",
        "preset_modes": ["eco", "comfort", "away"],
        "current_humidity": 45,
        "supported_features": 1 | 8 | 16 | 128 | 256,
    ]
}
