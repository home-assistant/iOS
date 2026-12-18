import Foundation

/// What the batteries set up by direction measured in one part of a stretch: the frontend's
/// `MeasuredBatteryFlows`. These are kept as they are; only the rest is estimated.
public struct EnergyMeasuredBatteryFlows: Equatable, Sendable {
    public var gridToBattery: Double?
    public var solarToBattery: Double?
    public var batteryToHome: Double?
    public var batteryToGrid: Double?

    public init(
        gridToBattery: Double? = nil,
        solarToBattery: Double? = nil,
        batteryToHome: Double? = nil,
        batteryToGrid: Double? = nil
    ) {
        self.gridToBattery = gridToBattery
        self.solarToBattery = solarToBattery
        self.batteryToHome = batteryToHome
        self.batteryToGrid = batteryToGrid
    }
}
