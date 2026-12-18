import HADashboardUI
import Shared

extension EnergyGaugeText {
    /// The frontend's words for a gauge's name, tooltip or fallback.
    var text: String {
        let gauge = L10n.NativeHome.Energy.Gauge.self
        return switch self {
        case .netReturnedGrid: gauge.netReturnedGrid
        case .netConsumedGrid: gauge.netConsumedGrid
        case .gridNeutralityTooltip: gauge.neutralityTooltip
        case .gridNeutralityColors: gauge.neutralityColors
        case .gridNeutralityNotCalculated: gauge.neutralityNotCalculated
        case .selfConsumedSolar: gauge.selfConsumedSolar
        case .solarConsumedTooltip: gauge.solarConsumedTooltip
        case .solarConsumedBatteryTooltip: gauge.solarConsumedBatteryTooltip
        case .notProducedSolar: gauge.notProducedSolar
        case .solarConsumedNotCalculated: gauge.solarConsumedNotCalculated
        case .selfSufficiency: gauge.selfSufficiency
        case .selfSufficiencyTooltip: gauge.selfSufficiencyTooltip
        case .selfSufficiencyNotCalculated: gauge.selfSufficiencyNotCalculated
        case .lowCarbonConsumed: gauge.lowCarbonConsumed
        case .lowCarbonTooltip: gauge.lowCarbonTooltip
        case .lowCarbonNotCalculated: gauge.lowCarbonNotCalculated
        case .entityNotFound: gauge.entityNotFound
        }
    }
}
