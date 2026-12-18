import Foundation

/// A series the electricity meters are summed into: the keys of the frontend's `EnergySumData`.
public enum EnergySumSeries: String, CaseIterable, Sendable {
    case fromGrid = "from_grid"
    case toGrid = "to_grid"
    case solar
    /// The home meter.
    case home
    case toBattery = "to_battery"
    case fromBattery = "from_battery"
    /// The battery directions, summed over the batteries set up by direction. These and the two
    /// totals below are only there when some battery is.
    case gridToBattery = "grid_to_battery"
    case solarToBattery = "solar_to_battery"
    case batteryToHome = "battery_to_home"
    case batteryToGrid = "battery_to_grid"
    /// What went into and came out of the batteries set up with totals.
    case toBatteryTotals = "to_battery_totals"
    case fromBatteryTotals = "from_battery_totals"

    init(_ flow: EnergyBatteryFlow) {
        switch flow {
        case .gridToBattery: self = .gridToBattery
        case .solarToBattery: self = .solarToBattery
        case .batteryToHome: self = .batteryToHome
        case .batteryToGrid: self = .batteryToGrid
        }
    }
}
