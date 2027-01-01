import Foundation
import HADashboardUIKit

/// Writes the amounts of the energy cards as the frontend rounds and scales them.
@MainActor
struct DashboardEnergyFigures {
    let presenter: DashboardEntityPresenter

    func number(_ value: Double, fractionDigits: ClosedRange<Int>) -> String {
        let formatter = NumberFormatter()
        formatter.locale = presenter.language
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = fractionDigits.lowerBound
        formatter.maximumFractionDigits = fractionDigits.upperBound
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    /// An amount as the frontend writes the cards' totals: at most two decimals, with its unit.
    func amount(_ value: Double, unit: String) -> String {
        "\(number(value, fractionDigits: 0 ... 2)) \(unit)"
    }

    /// `formatConsumptionShort`: scaled among Wh … TWh, or into a unit shared with others.
    func consumption(_ value: Double?, unit: String = "kWh", target: String? = nil) -> String {
        text(EnergyQuantity.consumption(value, unit: unit, targetUnit: target))
    }

    /// `formatPowerShort`: scaled among W … TW.
    func power(watts: Double) -> String {
        text(EnergyQuantity.power(watts: watts))
    }

    /// `formatFlowRateShort`: in gallons where the server measures lengths in miles.
    func flow(litresPerMinute: Double) -> String {
        presenter.wording.unitSystem["length"] == "mi"
            ? flow(litresPerMinute / EnergyLiveReading.litresPerGallon, unit: "gal/min")
            : flow(litresPerMinute, unit: "L/min")
    }

    func flow(_ value: Double, unit: String) -> String {
        "\(number(value, fractionDigits: 0 ... 1)) \(unit)"
    }

    private func text(_ quantity: EnergyQuantity) -> String {
        let digits = quantity.minimumFractionDigits ... quantity.maximumFractionDigits
        return "\(number(quantity.value, fractionDigits: digits)) \(quantity.unit)"
    }
}
