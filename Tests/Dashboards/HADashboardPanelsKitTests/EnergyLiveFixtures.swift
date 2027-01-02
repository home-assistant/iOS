import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import HAKit

/// A home whose energy meters say what they read at this moment: the sun shines, the battery charges, and
/// what is left over goes to the grid.
@MainActor
enum EnergyLiveFixtures {
    static let preferences = EnergyDashboardPreferences(
        sources: [
            .grid(EnergyGridSource(
                importStatistic: "sensor.grid_import",
                exportStatistic: "sensor.grid_export",
                rateStatistic: "sensor.grid_power"
            )),
            .solar(EnergySolarSource(statistic: "sensor.solar_production", rateStatistic: "sensor.solar_power")),
            .battery(EnergyBatterySource(
                chargeStatistic: "sensor.battery_charge",
                dischargeStatistic: "sensor.battery_discharge",
                rateStatistic: "sensor.battery_power",
                stateOfChargeEntity: "sensor.battery_level"
            )),
            .gas(EnergyResourceSource(statistic: "sensor.gas_meter", rateStatistic: "sensor.gas_flow")),
            .water(EnergyResourceSource(statistic: "sensor.water_meter", rateStatistic: "sensor.water_flow")),
        ],
        devices: [
            EnergyDashboardPreferences.Device(
                statistic: "sensor.washing_machine_energy",
                name: "Washing machine",
                rateStatistic: "sensor.washing_machine_power"
            ),
            EnergyDashboardPreferences.Device(
                statistic: "sensor.dishwasher_energy",
                name: "Dishwasher",
                rateStatistic: "sensor.dishwasher_power"
            ),
            // Too little to be drawn one by one.
            EnergyDashboardPreferences.Device(
                statistic: "sensor.doorbell_energy",
                rateStatistic: "sensor.doorbell_power"
            ),
            EnergyDashboardPreferences.Device(
                statistic: "sensor.charger_energy",
                rateStatistic: "sensor.charger_power"
            ),
        ],
        waterDevices: [
            EnergyDashboardPreferences.Device(
                statistic: "sensor.shower_water",
                name: "Shower",
                rateStatistic: "sensor.shower_flow"
            ),
        ]
    )

    static let readings: [(id: String, name: String, state: String, unit: String)] = [
        ("sensor.grid_power", "Grid power", "-0.62", "kW"),
        ("sensor.solar_power", "Solar power", "2400", "W"),
        ("sensor.battery_power", "Battery power", "-500", "W"),
        ("sensor.battery_level", "Battery level", "72", "%"),
        ("sensor.gas_flow", "Gas flow", "0.3", "m³/h"),
        ("sensor.water_flow", "Water flow", "9.5", "L/min"),
        ("sensor.washing_machine_power", "Washing machine power", "640", "W"),
        ("sensor.dishwasher_power", "Dishwasher power", "210", "W"),
        ("sensor.doorbell_power", "Doorbell power", "1.2", "W"),
        ("sensor.charger_power", "Charger power", "0.8", "W"),
        ("sensor.shower_flow", "Shower flow", "8", "L/min"),
    ]

    /// - Parameter unitSystem: the server's units by what they measure.
    static func context(unitSystem: [String: String] = [:]) -> DashboardContext {
        let context = DashboardContext(
            hass: DashboardPreviewFixtures.hass,
            states: DashboardStateStore(entities: readings.compactMap { reading in
                DashboardPreviewFixtures.entity(reading.id, reading.state, [
                    "friendly_name": reading.name,
                    "unit_of_measurement": reading.unit,
                    "device_class": reading.unit == "%" ? "battery" : "power",
                ])
            }),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(
                userData: ["language": "en", "time_zone": "server"],
                timeZone: DashboardPanelsPreviewFixtures.timeZone,
                unitSystem: unitSystem
            )
        )
        context.loadStatisticsDuringPeriod = { request in
            Dictionary(uniqueKeysWithValues: request.statisticIds.map { ($0, power(of: $0, over: request)) })
        }
        return context
    }

    static func host(unitSystem: [String: String] = [:]) -> DashboardPanelsPreviewHost {
        let host = DashboardPanelsPreviewHost(context: context(unitSystem: unitSystem))
        host.energyPreferences = preferences
        return host
    }

    /// A sunny day in kW, hour by hour: the battery fills up in the morning and is used in the evening.
    private static func power(
        of meter: String,
        over request: DashboardStatisticsRequest
    ) -> [DashboardStatisticsPoint] {
        (0 ..< 24).map { hour in
            let sun = max(0, 3 * sin((Double(hour) - 6) / 12 * .pi))
            let used = 0.5 + 0.8 * max(0, sin((Double(hour) - 15) / 8 * .pi))
            let battery = hour >= 9 && hour < 13 ? -0.9 : hour >= 19 ? 0.7 : 0
            let mean = switch meter {
            case "sensor.solar_power": sun
            case "sensor.battery_power": battery
            default: used - sun - battery
            }
            let start = request.start.addingTimeInterval(Double(hour) * 3600)
            return DashboardStatisticsPoint(start: start, end: start.addingTimeInterval(3600), mean: mean)
        }
    }
}
