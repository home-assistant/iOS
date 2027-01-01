import HADashboardUIKit

extension EnergyPhrase {
    /// The frontend's words for the phrase, around a name where it takes one.
    func text(name: String?, strings: DashboardPanelStrings) -> String {
        let name = name ?? ""
        switch self {
        case .grid: return strings.energyGrid
        case .solar: return strings.energySolar
        case .battery: return strings.energyBattery
        case .gas: return strings.energyGas
        case .water: return strings.energyWater
        case .namedGridImported: return strings.energyPhraseNamedGridImported(name)
        case .namedGridExported: return strings.energyPhraseNamedGridExported(name)
        case .namedBatteryCharged: return strings.energyPhraseNamedBatteryCharged(name)
        case .namedBatteryDischarged: return strings.energyPhraseNamedBatteryDischarged(name)
        case .solarTotal: return strings.energyPhraseSolarTotal
        case .batteryTotal: return strings.energyPhraseBatteryTotal
        case .gridTotal: return strings.energyPhraseGridTotal
        case .gasTotal: return strings.energyPhraseGasTotal
        case .waterTotal: return strings.energyPhraseWaterTotal
        case .totalCosts: return strings.energyPhraseTotalCosts
        case .namedGridConsumed: return strings.energyPhraseNamedGridConsumed(name)
        case .combinedFromGrid: return strings.energyGrid
        case .consumedSolar: return strings.energySolar
        case .consumedBattery: return strings.energyBattery
        case .untrackedConsumption: return strings.energyPhraseUntrackedConsumption
        case .overReportedConsumption: return strings.energyPhraseOverReportedConsumption
        case .untracked: return strings.energyPhraseUntracked(name)
        }
    }
}
