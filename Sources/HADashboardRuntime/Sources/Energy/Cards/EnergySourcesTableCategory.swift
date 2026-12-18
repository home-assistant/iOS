import Foundation

/// What a row of the sources table is about, which picks its bullet's colour: the table's
/// `colorPropertyMap`.
public enum EnergySourcesTableCategory: String, CaseIterable, Sendable {
    /// `--primary-color`.
    case home
    /// `--energy-solar-color`.
    case solar
    /// `--energy-battery-out-color` and `--energy-battery-in-color`.
    case batteryOut = "battery_out"
    case batteryIn = "battery_in"
    /// `--energy-grid-consumption-color` and `--energy-grid-return-color`.
    case gridConsumption = "grid_consumption"
    case gridReturn = "grid_return"
    /// `--energy-gas-color`, `--energy-water-color`.
    case gas
    case water
}
