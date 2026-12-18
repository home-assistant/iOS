import Foundation

/// A line of the distribution card along which a dot travels, named after the frontend's path
/// and dot classes.
public enum EnergyDistributionFlow: String, CaseIterable, Sendable {
    /// Solar to the grid, on the `return` path.
    case solarToGrid = "return"
    /// Solar to the home.
    case solarToHome = "solar"
    /// Grid to the home, on the `grid` path.
    case gridToHome = "grid"
    /// The home to the grid (export from generation that is not set up), backwards on `grid`.
    case homeToGrid = "grid-return"
    /// Solar into the battery.
    case solarToBattery = "battery-solar"
    /// Battery to the home.
    case batteryToHome = "battery-house"
    /// Grid into the battery, backwards on `battery-grid`.
    case gridToBattery = "battery-from-grid"
    /// Battery to the grid.
    case batteryToGrid = "battery-to-grid"

    /// Whether the dot runs from the path's end to its start.
    public var isReversed: Bool {
        self == .homeToGrid || self == .gridToBattery
    }
}
