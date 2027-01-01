#if os(tvOS)
import Foundation
import HAKit

/// A home with everything the energy dashboard can measure, for previews, tests and the demo app. Whoever
/// shows it says what the server recorded.
@MainActor
public enum TVEnergyPreviewFixtures {
    /// The meters of what each device used, with what it uses now in watts and where it is.
    private static let devices: [(id: String, name: String, watts: Double, area: String, partOf: String?)] = [
        ("heat_pump", "Heat pump", 1240, "utility", nil),
        ("ev_charger", "Car charger", 0, "garage", nil),
        ("kitchen", "Kitchen", 960, "kitchen", nil),
        ("oven", "Oven", 820, "kitchen", "kitchen"),
        ("fridge", "Fridge", 84, "kitchen", "kitchen"),
        ("washer", "Washer", 460, "utility", nil),
        ("office", "Office", 130, "office", nil),
        ("router", "Router", 2, "office", nil),
        ("doorbell", "Doorbell", 1, "hall", nil),
    ]

    public static let preferences = EnergyDashboardPreferences(
        sources: [
            .grid(EnergyGridSource(
                importStatistic: "sensor.grid_import",
                exportStatistic: "sensor.grid_export",
                costStatistic: "sensor.grid_cost",
                compensationStatistic: "sensor.grid_compensation",
                rateStatistic: "sensor.grid_power",
                name: "Grid"
            )),
            .solar(EnergySolarSource(
                statistic: "sensor.solar_roof",
                rateStatistic: "sensor.solar_power",
                name: "Roof"
            )),
            .solar(EnergySolarSource(statistic: "sensor.solar_shed", name: "Shed")),
            .battery(EnergyBatterySource(
                chargeStatistic: "sensor.battery_in",
                dischargeStatistic: "sensor.battery_out",
                rateStatistic: "sensor.battery_power",
                stateOfChargeEntity: "sensor.battery_level",
                name: "Battery"
            )),
            .gas(EnergyResourceSource(
                statistic: "sensor.gas",
                rateStatistic: "sensor.gas_flow",
                costStatistic: "sensor.gas_cost",
                name: "Gas"
            )),
            .water(EnergyResourceSource(statistic: "sensor.water", rateStatistic: "sensor.water_flow", name: "Water")),
        ],
        devices: devices.map { device in
            EnergyDashboardPreferences.Device(
                statistic: "sensor.\(device.id)_energy",
                name: device.name,
                rateStatistic: "sensor.\(device.id)_power",
                includedIn: device.partOf.map { "sensor.\($0)_energy" }
            )
        },
        waterDevices: [
            .init(statistic: "sensor.shower_water", name: "Shower", rateStatistic: "sensor.shower_flow"),
            .init(statistic: "sensor.washer_water", name: "Washer", rateStatistic: "sensor.washer_flow"),
        ],
        gasDevices: [.init(statistic: "sensor.boiler_gas", name: "Boiler", rateStatistic: "sensor.boiler_flow")]
    )

    public static let context: DashboardContext = {
        @MainActor func reading(_ id: String, _ state: String, _ unit: String) -> HAEntity {
            TVDashboardPreviewFixtures.entity("sensor.\(id)", state, [
                "friendly_name": id.replacingOccurrences(of: "_", with: " ").capitalized, "unit_of_measurement": unit,
            ])
        }
        let entities = [
            reading("grid_power", "0.7", "kW"), reading("solar_power", "2350", "W"),
            reading("battery_power", "-420", "W"), reading("battery_level", "64", "%"),
            reading("gas_flow", "0.9", "m³/h"), reading("boiler_flow", "0.8", "m³/h"),
            reading("water_flow", "13", "L/min"), reading("shower_flow", "9", "L/min"),
            reading("washer_flow", "2.5", "L/min"),
        ] + devices.flatMap { device in
            [reading("\(device.id)_power", String(device.watts), "W"), reading("\(device.id)_energy", "0", "kWh")]
        }
        let context = DashboardContext(
            hass: HomeAssistantSnapshot(
                entities: devices.flatMap { device in
                    ["power", "energy"].map {
                        DashboardEntityRegistryEntry(entityId: "sensor.\(device.id)_\($0)", areaId: device.area)
                    }
                },
                areas: [
                    DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
                    DashboardArea(areaId: "utility", name: "Utility room", floorId: "ground"),
                    DashboardArea(areaId: "hall", name: "Hall", floorId: "ground"),
                    DashboardArea(areaId: "office", name: "Office", floorId: "first"),
                    DashboardArea(areaId: "garage", name: "Garage"),
                ],
                floors: [
                    DashboardFloor(floorId: "ground", name: "Ground floor", level: 0),
                    DashboardFloor(floorId: "first", name: "First floor", level: 1),
                ]
            ),
            states: DashboardStateStore(entities: entities)
        )
        context.energyPreferences = preferences
        context.currency = "EUR"
        return context
    }()

    /// Every energy card there is.
    public static let view: HADashboardView = HADashboardParser.view(from: [
        "type": "sections",
        "sections": [
            ["cards": [
                ["type": "heading", "heading": "Energy", "icon": "mdi:lightning-bolt"],
                ["type": "energy-date-selection", "show_combine_sources": true],
                ["type": "energy-compare"],
                ["type": "energy-distribution", "title": "Energy distribution"],
                ["type": "energy-usage-graph", "title": "Energy usage"],
            ]],
            ["cards": [
                [
                    "type": "energy-solar-graph", "title": "Solar production", "grid_options": ["columns": 8],
                ],
                ["type": "energy-gas-graph", "title": "Gas", "grid_options": ["columns": 8]],
                ["type": "energy-water-graph", "title": "Water", "grid_options": ["columns": 8]],
                ["type": "energy-devices-graph", "title": "Devices"],
                ["type": "energy-devices-detail-graph", "title": "Devices, hour by hour"],
            ]],
            ["cards": [
                ["type": "energy-solar-consumed-gauge"],
                ["type": "energy-self-sufficiency-gauge"],
                ["type": "energy-grid-neutrality-gauge"],
                ["type": "energy-carbon-consumed-gauge"],
                ["type": "energy-sources-table", "title": "Sources"],
                ["type": "energy-grid-balance", "title": "Grid balance"],
                ["type": "power-sources-graph", "title": "Power sources"],
            ]],
            ["cards": [
                ["type": "energy-sankey", "title": "Energy flow"],
                ["type": "power-sankey", "title": "Power flow", "group_by_floor": false, "group_by_area": false],
                ["type": "water-sankey", "title": "Water"],
                ["type": "water-flow-sankey", "title": "Water, now"],
                ["type": "gas-sankey", "title": "Gas"],
                ["type": "gas-flow-sankey", "title": "Gas, now"],
            ]],
        ],
    ])
}
#endif
