import Foundation
import HADashboardKit

/// A home battery. It is set up either with one meter each way (into and out of it), or with a
/// meter per direction (from the grid, from the sun, to the home, to the grid).
public struct EnergyBatterySource: Equatable, Sendable {
    /// The meter of what went into the battery, for a battery set up with totals.
    public var chargeStatistic: String?
    /// The meter of what came out of it, for a battery set up with totals.
    public var dischargeStatistic: String?
    /// The meters per direction, for a battery set up by direction; `nil` otherwise.
    public var flows: EnergyBatteryFlowStatistics?
    /// The live power: positive while it discharges, negative while it charges.
    public var rateStatistic: String?
    /// The entity of how full it is, in percent.
    public var stateOfChargeEntity: String?
    /// Its usable capacity in kWh, or an entity that reports it in an energy unit.
    public var capacity: Double?
    public var capacityEntity: String?
    public var name: String?

    public init(
        chargeStatistic: String? = nil,
        dischargeStatistic: String? = nil,
        flows: EnergyBatteryFlowStatistics? = nil,
        rateStatistic: String? = nil,
        stateOfChargeEntity: String? = nil,
        capacity: Double? = nil,
        capacityEntity: String? = nil,
        name: String? = nil
    ) {
        self.chargeStatistic = chargeStatistic
        self.dischargeStatistic = dischargeStatistic
        self.flows = flows.flatMap { $0.isEmpty ? nil : $0 }
        self.rateStatistic = rateStatistic
        self.stateOfChargeEntity = stateOfChargeEntity
        self.capacity = capacity
        self.capacityEntity = capacityEntity
        self.name = name
    }

    /// Reads one battery source of `energy/get_prefs`.
    public init(value: HADashboardValue) {
        let statistic = { (key: String) in EnergyDashboardPreferences.statistic(value[key]) }
        self.init(
            chargeStatistic: statistic("stat_energy_to"),
            dischargeStatistic: statistic("stat_energy_from"),
            flows: EnergyBatteryFlowStatistics(
                gridToBattery: statistic("stat_energy_from_grid"),
                solarToBattery: statistic("stat_energy_from_solar"),
                batteryToHome: statistic("stat_energy_to_home"),
                batteryToGrid: statistic("stat_energy_to_grid")
            ),
            rateStatistic: statistic("stat_rate"),
            stateOfChargeEntity: statistic("stat_soc"),
            capacity: value["capacity"]?.doubleValue,
            capacityEntity: statistic("entity_capacity"),
            name: statistic("name")
        )
    }

    /// Whether it is set up by direction: the frontend's `isBatteryDirections`.
    public var isByDirection: Bool {
        flows != nil
    }

    /// The statistics whose sum is what went into the battery: the frontend's
    /// `getBatteryEnergyStatIds(...).charge`.
    public var chargeStatistics: [String] {
        if let flows {
            return [flows.gridToBattery, flows.solarToBattery].compactMap { $0 }
        }
        return [chargeStatistic].compactMap { $0 }
    }

    /// The statistics whose sum is what came out of the battery.
    public var dischargeStatistics: [String] {
        if let flows {
            return [flows.batteryToHome, flows.batteryToGrid].compactMap { $0 }
        }
        return [dischargeStatistic].compactMap { $0 }
    }

    /// The statistic that stands for the battery in keys and lookups: its first discharge one,
    /// else its first charge one.
    public var primaryStatistic: String {
        dischargeStatistics.first ?? chargeStatistics.first ?? ""
    }

    /// The name cards put before "charged" and "discharged": the frontend's `getBatteryName`. A
    /// battery set up with totals and no name has none, and its rows take their statistics'
    /// labels instead.
    public var label: EnergyLabel? {
        if let name {
            return .name(name)
        }
        return isByDirection ? .device(primaryStatistic) : nil
    }
}
