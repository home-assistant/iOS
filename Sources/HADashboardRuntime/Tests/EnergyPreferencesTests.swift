import Foundation
import HADashboardKit
@testable import HADashboardRuntime
import Testing

/// Reading `energy/get_prefs` in full, and the questions the strategy asks of it.
struct EnergyPreferencesTests {
    private let preferences = EnergyDashboardPreferences(value: [
        "energy_sources": [
            [
                "type": "grid",
                "stat_energy_from": "grid.in",
                "stat_energy_to": "grid.out",
                "stat_cost": "grid.cost",
                "stat_compensation": .null,
                "number_energy_price_export": 0.08,
                "stat_rate": "grid.power",
                "power_config": ["stat_rate_from": "a", "stat_rate_to": "b"],
                "name": "Main",
            ],
            [
                "type": "solar",
                "stat_energy_from": "solar",
                "stat_rate": "solar.power",
                "config_entry_solar_forecast": ["forecast_solar"],
            ],
            [
                "type": "battery",
                "stat_energy_from_grid": "b.from_grid",
                "stat_energy_to_home": "b.to_home",
                "stat_soc": "sensor.soc",
                "capacity": 13.5,
                "name": "Wall",
            ],
            ["type": "gas", "stat_energy_from": "gas", "stat_cost": "gas.cost", "stat_rate": "gas.rate"],
            ["type": "water", "stat_energy_from": "water", "number_energy_price": 0.002],
            ["type": "home", "stat_energy_to": "home", "stat_rate": "home.power", "name": "House"],
            ["type": "wind", "stat_energy_from": "wind"],
        ],
        "device_consumption": [
            ["stat_consumption": "heat_pump", "stat_rate": "heat_pump.power"],
            ["stat_consumption": "compressor", "included_in_stat": "heat_pump", "name": "Compressor"],
        ],
        "device_consumption_water": [["stat_consumption": "shower"]],
        "device_consumption_gas": [["stat_consumption": "stove", "stat_rate": "stove.rate"]],
    ])

    @Test func everySourceIsReadWithWhatTheCardsNeed() {
        #expect(preferences.sources.map(\.kind) == [.grid, .solar, .battery, .gas, .water, .home])
        #expect(preferences.gridSources == [EnergyGridSource(
            importStatistic: "grid.in",
            exportStatistic: "grid.out",
            costStatistic: "grid.cost",
            exportPriceNumber: 0.08,
            rateStatistic: "grid.power",
            hasPowerConfig: true,
            name: "Main"
        )])
        #expect(preferences.solarSources.first?.forecastConfigEntries == ["forecast_solar"])
        let battery = preferences.batterySources.first
        #expect(battery?.isByDirection == true)
        #expect(battery?.chargeStatistics == ["b.from_grid"])
        #expect(battery?.dischargeStatistics == ["b.to_home"])
        #expect(battery?.stateOfChargeEntity == "sensor.soc")
        #expect(battery?.capacity == 13.5)
        #expect(battery?.label == .name("Wall"))
        #expect(preferences.gasSources.first?.hasCosts == true)
        #expect(preferences.waterSources.first?.hasCosts == true)
        #expect(preferences.homeSources.first?.name == "House")
        #expect(preferences.devices == [
            .init(statistic: "heat_pump", rateStatistic: "heat_pump.power"),
            .init(statistic: "compressor", name: "Compressor", includedIn: "heat_pump"),
        ])
        #expect(preferences.devices.map(\.label) == [.device("heat_pump"), .name("Compressor")])
        #expect(preferences.waterDevices.map(\.statistic) == ["shower"])
        #expect(preferences.gasDevices.map(\.rateStatistic) == ["stove.rate"])
        // The flat lists the first native page reads are filled from the same reply.
        #expect(preferences.batteryIn == ["b.from_grid"])
        #expect(preferences.batteryOut == ["b.to_home"])
        #expect(preferences.gridExport == ["grid.out"])
    }

    @Test func thePredicatesAreTheFrontends() {
        #expect(preferences.hasGridSource && preferences.hasReturn && preferences.hasSolar && preferences.hasBattery)
        #expect(preferences.hasHomeSource && preferences.hasEnergySource)
        #expect(preferences.hasPowerSources && preferences.hasPowerDevices && preferences.hasGasRateSource)
        #expect(preferences.hasGasRateDevices && !preferences.hasWaterRateDevices && !preferences.hasWaterRateSource)
        #expect(preferences.hasNowViewContent)
        #expect(!preferences.hasCombinableSources())
        #expect(!EnergyDashboardPreferences().hasNowViewContent)
        #expect(EnergyDashboardPreferences().isEmpty)
        #expect(!EnergyDashboardPreferences(sources: [], waterDevices: [.init(statistic: "shower")]).isEmpty)
    }

    @Test func theStatisticsToFetchIncludeCosts() {
        let info = EnergyInfo(value: [
            "cost_sensors": ["water": "water.cost"],
            "solar_forecast_domains": ["forecast_solar"],
        ])
        #expect(info.solarForecastDomains == ["forecast_solar"])
        #expect(preferences.referencedStatistics(info: info) == [
            "grid.in", "grid.cost", "grid.out", "solar", "b.to_home", "b.from_grid", "gas", "gas.cost", "water",
            "water.cost", "home", "heat_pump", "compressor", "shower", "stove",
        ])
        #expect(preferences.referencedStatistics(info: info, kinds: [.water]) == ["water", "water.cost", "shower"])
        #expect(preferences.referencedRateStatistics == [
            "grid.power", "solar.power", "gas.rate", "home.power", "heat_pump.power", "stove.rate",
        ])
    }
}
