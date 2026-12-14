import Foundation
import HAKit
@testable import Shared
import Testing

struct EnergyInfoTests {
    @Test func decodesTheCostSensorsAndForecastDomains() throws {
        let info = try EnergyInfo(data: .dictionary([
            "cost_sensors": ["sensor.grid": "sensor.grid_cost"],
            "solar_forecast_domains": ["forecast_solar"],
        ]))
        #expect(info == EnergyInfo(
            costSensors: ["sensor.grid": "sensor.grid_cost"],
            solarForecastDomains: ["forecast_solar"]
        ))
    }

    @Test func missingFieldsDecodeAsEmpty() throws {
        let info = try EnergyInfo(data: .dictionary([:]))
        #expect(info == EnergyInfo(costSensors: [:], solarForecastDomains: []))
    }

    @Test func requestUsesTheEnergyInfoCommand() {
        #expect(HATypedRequest<EnergyInfo>.energyInfo().request.type == .webSocket("energy/info"))
    }
}
