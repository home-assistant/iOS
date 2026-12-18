import Foundation

/// The figures of the "Energy distribution" card, worked out as its card works them out. All
/// electricity is in kWh; `sharedUnit` is the one unit the card shows them all in.
public struct EnergyDistributionValues: Equatable, Sendable {
    public let hasGrid: Bool
    public let hasReturn: Bool
    public let hasSolar: Bool
    public let hasBattery: Bool
    public let hasGas: Bool
    public let hasWater: Bool

    /// What came from the grid, and went back to it (`nil` without export).
    public let fromGrid: Double
    public let returnedToGrid: Double?
    /// What the sun produced (`nil` without solar).
    public let solarProduction: Double?
    /// What went into and came out of the batteries (`nil` without one).
    public let batteryIn: Double?
    public let batteryOut: Double?
    /// What the gas and water meters grew by, in their own units (`nil` without them).
    public let gasUsage: Double?
    public let waterUsage: Double?

    /// What the home used from the sun, the batteries and the grid.
    public let solarConsumption: Double?
    public let batteryConsumption: Double?
    public let gridConsumption: Double
    /// The flows between the sources: each `nil` where one of its ends is not set up.
    public let solarToGrid: Double?
    public let solarToBattery: Double?
    public let batteryToGrid: Double?
    public let gridToBattery: Double?
    /// Export that neither the sun nor the batteries account for: generation that is not set up.
    public let homeToGrid: Double
    /// What the home used.
    public let homeConsumption: Double

    /// The grid's low-carbon energy, and the high-carbon part of what the home used from it, when
    /// the server reports carbon intensity.
    public let lowCarbonEnergy: Double?
    public let highCarbonConsumption: Double?

    /// The batteries' state of charge in percent, weighted by capacity; only while the stretch
    /// reaches now.
    public let batteryStateOfCharge: Double?

    /// The unit every electricity figure is shown in: the one the largest of them reads best in.
    public let sharedUnit: String
    public let homeArcs: EnergyDistributionHomeArcs
    /// The dots that run along the lines, with how many seconds one takes to cross: from 6 for
    /// the smallest flow to 1 for one that is all of them.
    public let dots: [EnergyDistributionDot]

    /// Reads a sensor's state: its number and its unit, `nil` without a numeric state.
    public typealias EntityReading = (String) -> (value: Double, unit: String?)?

    /// - Parameters:
    ///   - includesNow: Whether the stretch reaches the present, which is when the batteries'
    ///     current state of charge belongs on the card.
    ///   - entityReading: Reads the state of charge and capacity entities.
    ///   - carbonSignal: Whether the server has a carbon signal entity, and
    ///     `fossilEnergyConsumption` the reply to `energy/fossil_energy_consumption`.
    public init(
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges,
        includesNow: Bool = false,
        entityReading: EntityReading = { _ in nil },
        carbonSignal: EnergyCarbonSignal = .none,
        fossilEnergyConsumption: [String: Double]? = nil
    ) {
        let sum = EnergySumData(preferences: preferences, changes: changes)
        let total = EnergyConsumption(sum).total
        self.hasGrid = preferences.hasGridSource
        self.hasReturn = preferences.hasReturn
        self.hasSolar = preferences.hasSolar
        self.hasBattery = preferences.hasBattery
        self.hasGas = preferences.hasGasSource
        self.hasWater = preferences.hasWaterSource

        self.fromGrid = sum.total(.fromGrid) ?? 0
        self.returnedToGrid = hasReturn ? sum.total(.toGrid) ?? 0 : nil
        self.solarProduction = hasSolar ? sum.total(.solar) ?? 0 : nil
        self.batteryIn = hasBattery ? sum.total(.toBattery) ?? 0 : nil
        self.batteryOut = hasBattery ? sum.total(.fromBattery) ?? 0 : nil
        self.gasUsage = hasGas ? changes.growth(preferences.gasSources.map(\.statistic)) ?? 0 : nil
        self.waterUsage = hasWater ? changes.growth(preferences.waterSources.map(\.statistic)) ?? 0 : nil

        self.solarConsumption = hasSolar ? total.usedSolar : nil
        self.batteryToGrid = hasBattery && hasGrid ? total.batteryToGrid : nil
        self.gridToBattery = hasBattery && hasGrid ? total.gridToBattery : nil
        self.solarToGrid = hasSolar && hasGrid ? total.solarToGrid : nil
        self.solarToBattery = hasSolar && hasBattery ? total.solarToBattery : nil
        self.batteryConsumption = hasBattery ? max(total.usedBattery, 0) : nil
        self.gridConsumption = hasGrid ? max(total.usedGrid, 0) : 0
        self.homeToGrid = max((returnedToGrid ?? 0) - (solarToGrid ?? 0) - (batteryToGrid ?? 0), 0)
        self.homeConsumption = max(0, total.usedTotal)

        if hasGrid, carbonSignal != .none, let fossil = fossilEnergyConsumption {
            let highCarbon = fossil.values.reduce(0, +)
            self.lowCarbonEnergy = fromGrid - highCarbon
            self
                .highCarbonConsumption = gridConsumption != fromGrid ? highCarbon * (gridConsumption / fromGrid) :
                highCarbon
        } else {
            self.lowCarbonEnergy = nil
            self.highCarbonConsumption = nil
        }

        self.batteryStateOfCharge = includesNow
            ? Self.stateOfCharge(preferences.batterySources, entityReading: entityReading)
            : nil

        let largest = [
            lowCarbonEnergy ?? 0, solarProduction ?? 0, returnedToGrid ?? 0, fromGrid, homeConsumption,
            batteryIn ?? 0, batteryOut ?? 0,
        ].max() ?? 0
        self.sharedUnit = EnergyQuantity.consumption(largest, unit: "kWh").unit

        self.homeArcs = EnergyDistributionHomeArcs(
            usedSolar: solarConsumption ?? 0,
            usedBattery: batteryConsumption ?? 0,
            usedGrid: gridConsumption,
            hasSolar: hasSolar,
            hasGrid: hasGrid,
            highCarbonConsumption: highCarbonConsumption
        )

        let lines: [(EnergyDistributionFlow, Double?)] = [
            (.solarToGrid, solarToGrid),
            (.solarToHome, solarConsumption),
            (.gridToHome, gridConsumption),
            (.homeToGrid, homeToGrid),
            (.solarToBattery, solarToBattery),
            (.batteryToHome, batteryConsumption),
            (.gridToBattery, gridToBattery),
            (.batteryToGrid, batteryToGrid),
        ]
        let totalLines = lines.reduce(0) { $0 + ($1.1 ?? 0) }
        // Flows are differences of sums; anything that rounds to 0 Wh is noise.
        self.dots = lines.compactMap { flow, value in
            guard let value, value.frontendRounded(3) > 0 else { return nil }
            return EnergyDistributionDot(flow: flow, duration: 6 - value / totalLines * 5)
        }
    }

    /// The batteries' state of charge, weighted by capacity: a battery without one counts as the
    /// mean of those that have one, and all count alike when none has.
    static func stateOfCharge(_ batteries: [EnergyBatterySource], entityReading: EntityReading) -> Double? {
        let readings = batteries.compactMap { battery -> (soc: Double, capacity: Double?)? in
            guard let entity = battery.stateOfChargeEntity, let soc = entityReading(entity)?.value,
                  soc.isFinite else {
                return nil
            }
            return (soc, capacity(of: battery, entityReading: entityReading))
        }
        guard !readings.isEmpty else {
            return nil
        }
        let known = readings.compactMap(\.capacity)
        let mean = known.isEmpty ? 1 : known.reduce(0, +) / Double(known.count)
        var weights = 0.0
        var weighted = 0.0
        for reading in readings {
            let capacity = reading.capacity ?? mean
            weights += capacity
            weighted += reading.soc * capacity
        }
        return weighted / weights
    }

    /// A battery's usable capacity in kWh: the frontend's `getBatteryCapacity`.
    static func capacity(of battery: EnergyBatterySource, entityReading: EntityReading) -> Double? {
        var capacity = battery.capacity
        if let entity = battery.capacityEntity {
            let factors = ["Wh": 0.001, "kWh": 1.0, "MWh": 1000.0]
            if let reading = entityReading(entity), let factor = reading.unit.flatMap({ factors[$0] }) {
                capacity = reading.value * factor
            } else {
                capacity = nil
            }
        }
        guard let capacity, capacity.isFinite, capacity > 0 else {
            return nil
        }
        return capacity
    }
}
