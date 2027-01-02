#if os(tvOS)
import Foundation

/// Writes the names and the figures of the energy cards: a statistic by its entity's name or the recorder's,
/// a device by its device's name, and amounts as the frontend's cards round them.
@MainActor
struct TVEnergyWriter {
    let context: DashboardContext
    let metadata: [String: DashboardStatisticMetadata]
    let strings: TVEnergyStrings

    // MARK: - Names

    func text(_ label: EnergyLabel) -> String {
        switch label {
        case let .statistic(id):
            return entityName(id) ?? metadata[id]?.name ?? id
        case let .device(id):
            let device = context.hass.entities[id]?.deviceId.flatMap { context.hass.devices[$0] }
            return device?.displayName ?? entityName(id) ?? metadata[id]?.name ?? id
        case let .name(name):
            return name
        case .locationName:
            return strings.home
        case let .phrase(phrase):
            return text(phrase, name: "")
        case let .phrased(phrase, name), let .suffixed(name, phrase):
            return text(phrase, name: text(name))
        }
    }

    private func text(_ phrase: EnergyPhrase, name: String) -> String {
        switch phrase {
        case .grid, .combinedFromGrid: strings.grid
        case .solar, .consumedSolar: strings.solar
        case .battery, .consumedBattery: strings.battery
        case .gas: strings.gas
        case .water: strings.water
        case .namedGridImported: strings.imported(name)
        case .namedGridExported: strings.exported(name)
        case .namedBatteryCharged: strings.charged(name)
        case .namedBatteryDischarged: strings.discharged(name)
        case .namedGridConsumed: strings.consumed(name)
        case .solarTotal: strings.solarTotal
        case .batteryTotal: strings.batteryTotal
        case .gridTotal: strings.gridTotal
        case .gasTotal: strings.gasTotal
        case .waterTotal: strings.waterTotal
        case .totalCosts: strings.totalCosts
        case .untrackedConsumption: strings.untrackedConsumption
        case .overReportedConsumption: strings.overReportedConsumption
        case .untracked: strings.untracked(name)
        }
    }

    private func entityName(_ id: String) -> String? {
        context.states.entity(id).map { context.presenter.name(entityId: id, entity: $0) }
    }

    // MARK: - Figures

    func number(_ value: Double, fractionDigits: ClosedRange<Int> = 0 ... 2) -> String {
        let formatter = NumberFormatter()
        formatter.locale = context.presenter.language
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = fractionDigits.lowerBound
        formatter.maximumFractionDigits = fractionDigits.upperBound
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    /// A card's total: at most two decimals, and none for hundreds.
    func amount(_ value: Double, unit: String) -> String {
        "\(number(value, fractionDigits: 0 ... (abs(value) >= 100 ? 0 : 2))) \(unit)"
    }

    /// `formatConsumptionShort`: scaled among Wh … TWh, or into a unit shared with others.
    func consumption(_ value: Double?, unit: String = "kWh", target: String? = nil) -> String {
        text(EnergyQuantity.consumption(value, unit: unit, targetUnit: target))
    }

    /// `formatPowerShort`, with no more decimals than can be read as they change.
    func power(_ watts: Double) -> String {
        let quantity = EnergyQuantity.power(watts: watts)
        return "\(number(quantity.value, fractionDigits: 0 ... min(quantity.maximumFractionDigits, 2))) \(quantity.unit)"
    }

    func money(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = context.presenter.language
        formatter.numberStyle = .currency
        formatter.currencyCode = context.currency
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    private func text(_ quantity: EnergyQuantity) -> String {
        let digits = quantity.minimumFractionDigits ... quantity.maximumFractionDigits
        return "\(number(quantity.value, fractionDigits: digits)) \(quantity.unit)"
    }
}
#endif
