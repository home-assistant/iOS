import Foundation

/// A number scaled to the unit it reads best in, with how many fraction digits to show: what the
/// frontend's `formatConsumptionShort` and `formatPowerShort` decide before they format. The app
/// formats it for the locale.
public struct EnergyQuantity: Equatable, Sendable {
    public let value: Double
    public let unit: String
    public let minimumFractionDigits: Int
    public let maximumFractionDigits: Int

    public init(value: Double, unit: String, minimumFractionDigits: Int = 0, maximumFractionDigits: Int) {
        self.value = value
        self.unit = unit
        self.minimumFractionDigits = minimumFractionDigits
        self.maximumFractionDigits = maximumFractionDigits
    }

    private static let energyUnits = ["Wh", "kWh", "MWh", "GWh", "TWh"]
    private static let powerUnits = ["W", "kW", "MW", "GW", "TW"]

    /// An amount of energy moved among Wh, kWh, MWh, GWh and TWh: down while it is below 1, up
    /// while it is 1000 or more, or into `targetUnit` when one is given. Units outside that
    /// ladder (gas in m³) stay as they are. Shown with 2 fraction digits below 10, 1 below 100,
    /// none above, or with `displayPrecision` when the unit did not change.
    public static func consumption(
        _ value: Double?,
        unit: String,
        targetUnit: String? = nil,
        displayPrecision: Int? = nil
    ) -> EnergyQuantity {
        var scaled = value ?? 0
        var picked = unit
        let target = targetUnit.flatMap { energyUnits.firstIndex(of: $0) }
        if var index = energyUnits.firstIndex(of: unit) {
            while target.map({ $0 < index }) ?? (abs(scaled) < 1 && index > 0) {
                scaled *= 1000
                index -= 1
            }
            while target.map({ $0 > index }) ?? (abs(scaled) >= 1000 && index < energyUnits.count - 1) {
                scaled /= 1000
                index += 1
            }
            picked = energyUnits[index]
        }
        if let displayPrecision, picked == unit {
            return EnergyQuantity(
                value: scaled,
                unit: picked,
                minimumFractionDigits: displayPrecision,
                maximumFractionDigits: displayPrecision
            )
        }
        return EnergyQuantity(value: scaled, unit: picked, maximumFractionDigits: shortFractionDigits(scaled))
    }

    /// A power in watts moved up among W, kW, MW, GW and TW while it is 1000 or more: whole watts,
    /// or up to 3 fraction digits from kW on.
    public static func power(watts: Double) -> EnergyQuantity {
        var scaled = watts
        var index = 0
        while abs(scaled) >= 1000, index < powerUnits.count - 1 {
            scaled /= 1000
            index += 1
        }
        return EnergyQuantity(value: scaled, unit: powerUnits[index], maximumFractionDigits: index == 0 ? 0 : 3)
    }

    private static func shortFractionDigits(_ value: Double) -> Int {
        switch abs(value) {
        case ..<10: 2
        case ..<100: 1
        default: 0
        }
    }
}
