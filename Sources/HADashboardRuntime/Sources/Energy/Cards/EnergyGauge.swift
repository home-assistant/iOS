import Foundation

/// What one gauge of the Electricity view shows: its figure and words, worked out as its card
/// does, or the sentence it shows instead, or nothing at all.
public struct EnergyGauge: Equatable, Sendable {
    public let kind: EnergyGaugeKind
    /// Whether the card draws nothing: the meter it is about is not set up (no grid import for
    /// grid neutrality, no solar for solar consumed, no carbon signal entity for carbon).
    public let isHidden: Bool
    /// The figure: from -1 (all exported) to 1 (all imported) for grid neutrality, a percentage
    /// for the others. `nil` shows `text` alone instead of the gauge.
    public let value: Double?
    /// The colour of a percentage gauge; grid neutrality's needle sits on a two-coloured arc.
    public let severity: EnergyGaugeSeverity?
    /// Grid neutrality's text in the arc: how many kWh imports and exports differ by.
    public let netEnergy: Double?
    /// The name under the gauge, or the sentence shown without one.
    public let text: EnergyGaugeText?
    /// The paragraphs of the info tooltip.
    public let tooltip: [EnergyGaugeText]

    public init(
        kind: EnergyGaugeKind,
        isHidden: Bool = false,
        value: Double? = nil,
        severity: EnergyGaugeSeverity? = nil,
        netEnergy: Double? = nil,
        text: EnergyGaugeText? = nil,
        tooltip: [EnergyGaugeText] = []
    ) {
        self.kind = kind
        self.isHidden = isHidden
        self.value = value
        self.severity = severity
        self.netEnergy = netEnergy
        self.text = text
        self.tooltip = tooltip
    }

    /// Works a gauge out from the changes of the stretch. The carbon gauge also needs whether the
    /// server has a carbon signal entity (`co2signal`, in %) and whether it has a state, and the
    /// reply to `energy/fossil_energy_consumption`.
    public init(
        _ kind: EnergyGaugeKind,
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges,
        carbonSignal: EnergyCarbonSignal = .none,
        fossilEnergyConsumption: [String: Double]? = nil
    ) {
        let sum = EnergySumData(preferences: preferences, changes: changes)
        switch kind {
        case .gridNeutrality: self = Self.gridNeutrality(sum)
        case .solarConsumed: self = Self.solarConsumed(sum)
        case .selfSufficiency: self = Self.selfSufficiency(sum)
        case .carbonConsumed:
            self = Self.carbonConsumed(sum, signal: carbonSignal, fossil: fossilEnergyConsumption)
        }
    }

    static func gridNeutrality(_ sum: EnergySumData) -> EnergyGauge {
        guard let consumed = sum.total(.fromGrid) else {
            return EnergyGauge(kind: .gridNeutrality, isHidden: true)
        }
        let returned = sum.total(.toGrid) ?? 0
        let value: Double = if returned > consumed {
            -(1 - consumed / returned)
        } else if returned < consumed {
            1 - returned / consumed
        } else {
            0
        }
        return EnergyGauge(
            kind: .gridNeutrality,
            value: value,
            netEnergy: abs(returned - consumed),
            text: returned >= consumed ? .netReturnedGrid : .netConsumedGrid,
            tooltip: [.gridNeutralityTooltip, .gridNeutralityColors]
        )
    }

    static func solarConsumed(_ sum: EnergySumData) -> EnergyGauge {
        guard sum.total(.solar) != nil else {
            return EnergyGauge(kind: .solarConsumed, isHidden: true)
        }
        let hasExport = sum.total(.toGrid) != nil
        let hasBattery = sum.series[.toBattery] != nil || sum.series[.fromBattery] != nil
        guard hasExport, let value = solarConsumedShare(sum, hasBattery: hasBattery) else {
            return EnergyGauge(
                kind: .solarConsumed,
                text: hasExport ? .notProducedSolar : .solarConsumedNotCalculated
            )
        }
        return EnergyGauge(
            kind: .solarConsumed,
            value: value,
            severity: value > 75 ? .green : value < 50 ? .yellow : .normal,
            text: .selfConsumedSolar,
            tooltip: [.solarConsumedTooltip, .solarConsumedBatteryTooltip]
        )
    }

    /// The share of the solar production the home used, in percent: the frontend's
    /// `calculateSolarConsumedGauge`. With a battery, what the sun charged it with is followed
    /// through it, last in first out, to the home or the grid; what comes out of an empty stack
    /// was stored before the stretch and is left out.
    public static func solarConsumedShare(_ sum: EnergySumData, hasBattery: Bool) -> Double? {
        guard let production = sum.total(.solar), production != 0 else {
            return nil
        }
        let consumption = EnergyConsumption(sum)
        guard hasBattery else {
            return consumption.total.usedSolar / production * 100
        }
        var solarConsumed = 0.0
        var solarReturned = 0.0
        var stack: [(isSolar: Bool, value: Double)] = []

        func drain(_ amount: Double) -> (energy: Double, isSolar: Bool) {
            let last = stack[stack.count - 1]
            if amount >= last.value {
                stack.removeLast()
                return (last.value, last.isSolar)
            }
            stack[stack.count - 1].value -= amount
            return (amount, last.isSolar)
        }

        for start in sum.timestamps {
            let flows = consumption[start]
            solarConsumed += flows.usedSolar
            solarReturned += flows.solarToGrid
            if flows.gridToBattery != 0 {
                stack.append((false, flows.gridToBattery))
            }
            if flows.solarToBattery != 0 {
                stack.append((true, flows.solarToBattery))
            }
            var usedBattery = flows.usedBattery
            while usedBattery > 0, !stack.isEmpty {
                let (energy, isSolar) = drain(usedBattery)
                if isSolar {
                    solarConsumed += energy
                }
                usedBattery -= energy
            }
            var batteryToGrid = flows.batteryToGrid
            while batteryToGrid > 0, !stack.isEmpty {
                let (energy, isSolar) = drain(batteryToGrid)
                if isSolar {
                    solarReturned += energy
                }
                batteryToGrid -= energy
            }
        }
        let total = solarConsumed + solarReturned
        return total != 0 ? solarConsumed / total * 100 : nil
    }

    static func selfSufficiency(_ sum: EnergySumData) -> EnergyGauge {
        let fromGrid = sum.total(.fromGrid) ?? 0
        let used = max(0, EnergyConsumption(sum).total.usedTotal)
        guard used > 0 else {
            return EnergyGauge(kind: .selfSufficiency, text: .selfSufficiencyNotCalculated)
        }
        let value = (1 - min(1, fromGrid / used)) * 100
        return EnergyGauge(
            kind: .selfSufficiency,
            value: value,
            severity: value > 75 ? .green : value < 50 ? .yellow : .normal,
            text: .selfSufficiency,
            tooltip: [.selfSufficiencyTooltip]
        )
    }

    static func carbonConsumed(
        _ sum: EnergySumData,
        signal: EnergyCarbonSignal,
        fossil: [String: Double]?
    ) -> EnergyGauge {
        switch signal {
        case .none:
            return EnergyGauge(kind: .carbonConsumed, isHidden: true)
        case .withoutState:
            return EnergyGauge(kind: .carbonConsumed, text: .entityNotFound)
        case .available:
            break
        }
        var value: Double?
        if let fossil {
            let highCarbon = fossil.values.reduce(0, +)
            let consumed = (sum.total(.fromGrid) ?? 0) + max(0, (sum.total(.solar) ?? 0) - (sum.total(.toGrid) ?? 0))
            if consumed != 0 {
                value = ((1 - highCarbon / consumed) * 100).frontendRounded()
            }
        }
        guard let value else {
            return EnergyGauge(kind: .carbonConsumed, text: .lowCarbonNotCalculated)
        }
        return EnergyGauge(
            kind: .carbonConsumed,
            value: value,
            severity: value < 10 ? .red : value < 30 ? .yellow : value > 75 ? .green : .normal,
            text: .lowCarbonConsumed,
            tooltip: [.lowCarbonTooltip]
        )
    }
}
