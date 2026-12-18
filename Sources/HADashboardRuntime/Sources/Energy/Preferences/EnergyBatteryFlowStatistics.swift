import Foundation

/// The four ways energy moves through a battery set up by direction, each measured on its own:
/// the frontend's `BatteryFlowStatIds`. A direction that is not measured is `nil`.
public struct EnergyBatteryFlowStatistics: Equatable, Sendable {
    public var gridToBattery: String?
    public var solarToBattery: String?
    public var batteryToHome: String?
    public var batteryToGrid: String?

    public init(
        gridToBattery: String? = nil,
        solarToBattery: String? = nil,
        batteryToHome: String? = nil,
        batteryToGrid: String? = nil
    ) {
        self.gridToBattery = gridToBattery
        self.solarToBattery = solarToBattery
        self.batteryToHome = batteryToHome
        self.batteryToGrid = batteryToGrid
    }

    /// Whether any direction is measured, which is what sets a battery up by direction.
    public var isEmpty: Bool {
        gridToBattery == nil && solarToBattery == nil && batteryToHome == nil && batteryToGrid == nil
    }

    /// The statistic of one direction.
    public subscript(flow: EnergyBatteryFlow) -> String? {
        switch flow {
        case .gridToBattery: gridToBattery
        case .solarToBattery: solarToBattery
        case .batteryToHome: batteryToHome
        case .batteryToGrid: batteryToGrid
        }
    }
}
