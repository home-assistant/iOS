import Foundation

/// Climate entities as the server sends them, shared by the unit and snapshot tests.
enum ClimateFixtures {
    /// A thermostat that supports a target temperature and range, fan, preset and swing modes.
    static let thermostat: [String: Any] = [
        "hvac_modes": ["off", "heat", "cool", "heat_cool"],
        "hvac_action": "heating",
        "current_temperature": 19.5,
        "temperature": 21,
        "target_temp_low": 18,
        "target_temp_high": 24,
        "min_temp": 5,
        "max_temp": 30,
        "target_temp_step": 0.1,
        "fan_mode": "auto",
        "fan_modes": ["auto", "low", "high"],
        "swing_mode": "off",
        "swing_modes": ["off", "vertical"],
        "preset_mode": "eco",
        "preset_modes": ["eco", "comfort"],
        "current_humidity": 45,
        "humidity": 50,
        "min_humidity": 20,
        "max_humidity": 80,
        "supported_features": 1 | 2 | 8 | 16 | 32,
    ]
}
