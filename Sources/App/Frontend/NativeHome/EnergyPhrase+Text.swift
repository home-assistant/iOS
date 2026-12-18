import HADashboardUI
import Shared

extension EnergyPhrase {
    /// The frontend's words for the phrase, around a name where it takes one.
    func text(name: String?) -> String {
        let phrase = L10n.NativeHome.Energy.Phrase.self
        let name = name ?? ""
        switch self {
        case .grid: return L10n.NativeHome.Energy.grid
        case .solar: return L10n.NativeHome.Energy.solar
        case .battery: return L10n.NativeHome.Energy.battery
        case .gas: return L10n.NativeHome.Energy.gas
        case .water: return L10n.NativeHome.Energy.water
        case .namedGridImported: return phrase.namedGridImported(name)
        case .namedGridExported: return phrase.namedGridExported(name)
        case .namedBatteryCharged: return phrase.namedBatteryCharged(name)
        case .namedBatteryDischarged: return phrase.namedBatteryDischarged(name)
        case .solarTotal: return phrase.solarTotal
        case .batteryTotal: return phrase.batteryTotal
        case .gridTotal: return phrase.gridTotal
        case .gasTotal: return phrase.gasTotal
        case .waterTotal: return phrase.waterTotal
        case .totalCosts: return phrase.totalCosts
        case .namedGridConsumed: return phrase.namedGridConsumed(name)
        case .combinedFromGrid: return L10n.NativeHome.Energy.grid
        case .consumedSolar: return L10n.NativeHome.Energy.solar
        case .consumedBattery: return L10n.NativeHome.Energy.battery
        case .untrackedConsumption: return phrase.untrackedConsumption
        case .overReportedConsumption: return phrase.overReportedConsumption
        case .untracked: return phrase.untracked(name)
        }
    }
}
