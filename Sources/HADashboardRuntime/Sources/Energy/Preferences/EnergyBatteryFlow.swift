import Foundation

/// A way energy moves through a battery, as the frontend's `BATTERY_FLOW_KEYS` name them.
public enum EnergyBatteryFlow: String, CaseIterable, Sendable {
    case gridToBattery = "grid_to_battery"
    case solarToBattery = "solar_to_battery"
    case batteryToHome = "battery_to_home"
    case batteryToGrid = "battery_to_grid"
}
