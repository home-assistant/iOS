#if !os(watchOS)
import Foundation

/// How much energy moved along each line of an ``HAEnergyDistributionCard``, in one unit (kWh for
/// electricity). Only used to decide which lines carry a moving dot and how fast it goes — the
/// figures a person reads are the formatted strings on the circles.
///
/// A dot runs along a line whose amount rounds above zero at three decimals, taking
/// `6 − (amount / sum of all amounts) × 5` seconds per trip, as `renderEnergyFlowDots` does.
public struct HAEnergyDistributionFlows: Equatable, Sendable {
    public var gridToHome: Double
    /// Export that came from neither solar nor batteries; runs backwards along the grid line.
    public var homeToGrid: Double
    public var solarToHome: Double
    public var solarToGrid: Double
    public var solarToBattery: Double
    public var batteryToHome: Double
    public var gridToBattery: Double
    public var batteryToGrid: Double
    /// Gas used; any amount runs a dot down the gas connector every two seconds.
    public var gas: Double
    /// Water used; any amount runs a dot along the water connector every two seconds.
    public var water: Double

    public init(
        gridToHome: Double = 0,
        homeToGrid: Double = 0,
        solarToHome: Double = 0,
        solarToGrid: Double = 0,
        solarToBattery: Double = 0,
        batteryToHome: Double = 0,
        gridToBattery: Double = 0,
        batteryToGrid: Double = 0,
        gas: Double = 0,
        water: Double = 0
    ) {
        self.gridToHome = gridToHome
        self.homeToGrid = homeToGrid
        self.solarToHome = solarToHome
        self.solarToGrid = solarToGrid
        self.solarToBattery = solarToBattery
        self.batteryToHome = batteryToHome
        self.gridToBattery = gridToBattery
        self.batteryToGrid = batteryToGrid
        self.gas = gas
        self.water = water
    }

    /// The sum the dot speeds are relative to: every electricity flow.
    var total: Double {
        gridToHome + homeToGrid + solarToHome + solarToGrid + solarToBattery + batteryToHome + gridToBattery
            + batteryToGrid
    }

    /// The frontend's `hasFlow`: the amount rounds to more than zero at three decimals.
    static func hasFlow(_ value: Double) -> Bool {
        (value * 1000).rounded() / 1000 > 0
    }

    /// Seconds per trip for a dot carrying `value`.
    func duration(for value: Double) -> Double {
        guard total > 0 else { return 6 }
        return 6 - (value / total) * 5
    }
}

extension HAEnergyDistributionFlows: FrontendComponent {
    public static var frontendComponentName: String { "energy-flow-dots" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
