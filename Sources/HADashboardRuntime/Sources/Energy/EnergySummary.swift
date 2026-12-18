import Foundation

/// What a home did with its energy over a stretch: the figures the frontend's energy cards show,
/// worked out as `energy-distribution` and `energy-usage-graph` work them out.
public struct EnergySummary: Equatable, Sendable {
    public let gridImport: Double
    public let gridExport: Double
    public let solar: Double
    public let batteryIn: Double
    public let batteryOut: Double
    public let gas: Double
    public let water: Double

    public init(preferences: EnergyDashboardPreferences, changes: EnergyChanges) {
        self.gridImport = changes.total(preferences.gridImport)
        self.gridExport = changes.total(preferences.gridExport)
        self.solar = changes.total(preferences.solar)
        self.batteryIn = changes.total(preferences.batteryIn)
        self.batteryOut = changes.total(preferences.batteryOut)
        self.gas = changes.total(preferences.gas)
        self.water = changes.total(preferences.water)
    }

    /// The solar energy the home used itself: what was produced, less what went to the grid and
    /// into the batteries.
    public var solarConsumed: Double {
        Self.solarConsumed(solar: solar, gridExport: gridExport, batteryIn: batteryIn)
    }

    /// The electricity the home used: from the grid, the sun and the batteries, less what went
    /// back to the grid or into the batteries.
    public var homeConsumption: Double {
        max(gridImport + solar + batteryOut - gridExport - batteryIn, 0)
    }

    static func solarConsumed(solar: Double, gridExport: Double, batteryIn: Double) -> Double {
        max(solar - gridExport - batteryIn, 0)
    }

    /// The electricity the home used in each part of a stretch, by where it came from: the bars
    /// of the frontend's usage graph, in its order.
    public static func usage(preferences: EnergyDashboardPreferences, changes: EnergyChanges) -> [EnergyUsage] {
        let grid = changes.byStart(preferences.gridImport)
        let export = changes.byStart(preferences.gridExport)
        let solar = changes.byStart(preferences.solar)
        let batteryIn = changes.byStart(preferences.batteryIn)
        let batteryOut = changes.byStart(preferences.batteryOut)
        return changes.starts.map { start in
            EnergyUsage(
                start: start,
                fromGrid: grid[start] ?? 0,
                fromSolar: solarConsumed(
                    solar: solar[start] ?? 0,
                    gridExport: export[start] ?? 0,
                    batteryIn: batteryIn[start] ?? 0
                ),
                fromBattery: batteryOut[start] ?? 0
            )
        }
        .filter { $0.fromGrid > 0 || $0.fromSolar > 0 || $0.fromBattery > 0 || preferences.hasElectricity }
    }
}
