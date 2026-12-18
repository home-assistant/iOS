import Foundation

/// Where electricity went in one part of a stretch, or over all of it: the frontend's
/// `ConsumptionResult`.
public struct EnergyFlows: Equatable, Sendable {
    /// What the home used.
    public var usedTotal: Double
    /// What the home used from the sun, the batteries and the grid.
    public var usedSolar: Double
    public var usedBattery: Double
    public var usedGrid: Double
    public var gridToBattery: Double
    public var solarToBattery: Double
    public var solarToGrid: Double
    public var batteryToGrid: Double

    public init(
        usedTotal: Double = 0,
        usedSolar: Double = 0,
        usedBattery: Double = 0,
        usedGrid: Double = 0,
        gridToBattery: Double = 0,
        solarToBattery: Double = 0,
        solarToGrid: Double = 0,
        batteryToGrid: Double = 0
    ) {
        self.usedTotal = usedTotal
        self.usedSolar = usedSolar
        self.usedBattery = usedBattery
        self.usedGrid = usedGrid
        self.gridToBattery = gridToBattery
        self.solarToBattery = solarToBattery
        self.solarToGrid = solarToGrid
        self.batteryToGrid = batteryToGrid
    }

    /// Splits what the meters read into flows: the frontend's `computeConsumptionSingle`.
    /// Batteries set up by direction pass what they measured in `measured`, and the input's
    /// battery figures then hold only the batteries set up with totals. `usedTotal` stands for
    /// what the home used when a meter says so.
    public static func split(
        _ input: EnergyFlowInput,
        measured: EnergyMeasuredBatteryFlows? = nil,
        usedTotal: Double? = nil
    ) -> EnergyFlows {
        guard let measured else {
            return infer(input, usedTotal: usedTotal)
        }
        let clamp = { (value: Double?) in max(value ?? 0, 0) }
        let gridToBattery = clamp(measured.gridToBattery)
        let solarToBattery = clamp(measured.solarToBattery)
        let batteryToHome = clamp(measured.batteryToHome)
        let batteryToGrid = clamp(measured.batteryToGrid)
        let fromGrid = clamp(input.fromGrid)
        let toGrid = clamp(input.toGrid)
        let solar = clamp(input.solar)
        // A flow without a meter set up never passed one, so it stays out of the home's use.
        let metered = { (meter: Double?, flow: Double) in meter == nil ? 0 : flow }
        let toBattery = clamp(input.toBattery) + metered(input.fromGrid, gridToBattery)
            + metered(input.solar, solarToBattery)
        let fromBattery = clamp(input.fromBattery) + batteryToHome + metered(input.toGrid, batteryToGrid)
        let total = usedTotal ?? fromGrid + solar + fromBattery - toGrid - toBattery

        // Only what the measured flows leave over is estimated.
        var inferred = infer(
            EnergyFlowInput(
                fromGrid: max(fromGrid - gridToBattery, 0),
                toGrid: max(toGrid - batteryToGrid, 0),
                solar: max(solar - solarToBattery, 0),
                toBattery: input.toBattery,
                fromBattery: input.fromBattery
            ),
            usedTotal: max(total - batteryToHome, 0)
        )
        inferred.gridToBattery += gridToBattery
        inferred.solarToBattery += solarToBattery
        inferred.batteryToGrid += batteryToGrid
        inferred.usedBattery += batteryToHome
        inferred.usedTotal = total
        return inferred
    }

    /// The frontend's `inferConsumption`: fills the flows in its order of priority.
    ///
    /// 1. Grid import beyond what the home used went into the battery.
    /// 2. The sun charges the battery, 3. then exports. 4. The battery exports.
    /// 5. The grid charges the battery. 6. The home uses the sun, 7. the battery, 8. the grid.
    static func infer(_ input: EnergyFlowInput, usedTotal: Double?) -> EnergyFlows {
        var toGrid = max(input.toGrid ?? 0, 0)
        var toBattery = max(input.toBattery ?? 0, 0)
        var solar = max(input.solar ?? 0, 0)
        var fromGrid = max(input.fromGrid ?? 0, 0)
        var fromBattery = max(input.fromBattery ?? 0, 0)

        let total = usedTotal ?? fromGrid + solar + fromBattery - toGrid - toBattery
        var remaining = max(total, 0)

        // Grid import the home did not use must have charged the battery. Taken first, or it
        // could be left with nowhere to go once the sun has filled the battery.
        let excessGrid = max(0, min(toBattery, fromGrid - remaining))
        var gridToBattery = excessGrid
        toBattery -= excessGrid
        fromGrid -= excessGrid

        let solarToBattery = min(solar, toBattery)
        toBattery -= solarToBattery
        solar -= solarToBattery

        let solarToGrid = min(solar, toGrid)
        toGrid -= solarToGrid
        solar -= solarToGrid

        let batteryToGrid = min(fromBattery, toGrid)
        fromBattery -= batteryToGrid

        let secondGridToBattery = min(fromGrid, toBattery)
        gridToBattery += secondGridToBattery
        fromGrid -= secondGridToBattery

        let usedSolar = min(remaining, solar)
        remaining -= usedSolar

        let usedBattery = min(fromBattery, remaining)
        remaining -= usedBattery

        let usedGrid = min(remaining, fromGrid)

        return EnergyFlows(
            usedTotal: total,
            usedSolar: usedSolar,
            usedBattery: usedBattery,
            usedGrid: usedGrid,
            gridToBattery: gridToBattery,
            solarToBattery: solarToBattery,
            solarToGrid: solarToGrid,
            batteryToGrid: batteryToGrid
        )
    }

    static func + (lhs: EnergyFlows, rhs: EnergyFlows) -> EnergyFlows {
        EnergyFlows(
            usedTotal: lhs.usedTotal + rhs.usedTotal,
            usedSolar: lhs.usedSolar + rhs.usedSolar,
            usedBattery: lhs.usedBattery + rhs.usedBattery,
            usedGrid: lhs.usedGrid + rhs.usedGrid,
            gridToBattery: lhs.gridToBattery + rhs.gridToBattery,
            solarToBattery: lhs.solarToBattery + rhs.solarToBattery,
            solarToGrid: lhs.solarToGrid + rhs.solarToGrid,
            batteryToGrid: lhs.batteryToGrid + rhs.batteryToGrid
        )
    }
}
