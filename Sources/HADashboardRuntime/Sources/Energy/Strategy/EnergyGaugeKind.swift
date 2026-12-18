import Foundation

/// The gauges of the Electricity view, in the order it shows them.
public enum EnergyGaugeKind: String, CaseIterable, Sendable {
    case gridNeutrality = "energy-grid-neutrality-gauge"
    case solarConsumed = "energy-solar-consumed-gauge"
    case selfSufficiency = "energy-self-sufficiency-gauge"
    case carbonConsumed = "energy-carbon-consumed-gauge"

    /// The key that hides it.
    public var cardKey: EnergyCardKey {
        switch self {
        case .gridNeutrality: .electricityGridNeutralityGauge
        case .solarConsumed: .electricitySolarConsumedGauge
        case .selfSufficiency: .electricitySelfSufficiencyGauge
        case .carbonConsumed: .electricityCarbonConsumedGauge
        }
    }
}
