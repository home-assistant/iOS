import Foundation

/// What a series of the usage graph ("Electricity") shows, by the frontend's series key: which
/// colour it takes and where it stacks.
public enum EnergyUsageSeriesKind: String, CaseIterable, Sendable {
    /// Battery charge, below the axis: `--energy-battery-in-color`.
    case toBattery = "to_battery"
    /// Grid export, below the axis: `--energy-grid-return-color`.
    case toGrid = "to_grid"
    /// Solar the home used: `--energy-solar-color`.
    case usedSolar = "used_solar"
    /// Battery discharge that reached the home: `--energy-battery-out-color`.
    case fromBattery = "from_battery"
    /// Battery use that cannot be put down to one battery.
    case usedBattery = "used_battery"
    /// Grid import: `--energy-grid-consumption-color`.
    case fromGrid = "from_grid"
    /// Grid use that cannot be put down to one connection.
    case usedGrid = "used_grid"
    /// What a home meter measured beyond the sources: `--primary-color`.
    case usedHome = "used_home"

    /// Its place in the stack, from the bottom: `stackOrder`.
    public var stackOrder: Int {
        switch self {
        case .toBattery: 1
        case .toGrid: 2
        case .usedSolar: 3
        case .fromBattery, .usedBattery: 4
        case .fromGrid, .usedGrid: 5
        case .usedHome: 6
        }
    }

    /// Whether it is drawn below the axis.
    public var isNegative: Bool {
        self == .toBattery || self == .toGrid
    }
}
