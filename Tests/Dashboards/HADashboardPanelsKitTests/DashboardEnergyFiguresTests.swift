@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// How the energy cards write what the live meters read.
@MainActor
struct DashboardEnergyFiguresTests {
    private func figures(unitSystem: [String: String] = [:]) -> DashboardEnergyFigures {
        DashboardEnergyFigures(presenter: EnergyLiveFixtures.context(unitSystem: unitSystem).presenter)
    }

    @Test func powerIsScaled() {
        #expect(figures().power(watts: 850.4) == "850 W")
        #expect(figures().power(watts: 2400) == "2.4 kW")
    }

    @Test func aFlowIsInLitresOrInGallonsWhereLengthsAreInMiles() {
        #expect(figures(unitSystem: ["length": "km"]).flow(litresPerMinute: 9.54) == "9.5 L/min")
        #expect(figures(unitSystem: ["length": "mi"]).flow(litresPerMinute: 3.785411784) == "1 gal/min")
    }

    @Test func anAmountHasAtMostTwoDecimals() {
        #expect(figures().amount(1.239, unit: "m³") == "1.24 m³")
        #expect(figures().consumption(0.25) == "250 Wh")
        #expect(figures().consumption(0.25, target: "kWh") == "0.25 kWh")
    }
}
