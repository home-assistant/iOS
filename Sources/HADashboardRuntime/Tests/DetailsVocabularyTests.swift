@testable import HADashboardRuntime
import Testing

/// The vocabularies the details of thermostats, water heaters and lights share with the server and
/// the frontend.
struct DetailsVocabularyTests {
    // MARK: - Thermostats

    @Test func aThermostatsActionsAreCores() {
        #expect(HvacAction.allCases.map(\.rawValue) == [
            "cooling", "defrosting", "drying", "fan", "heating", "idle", "off", "preheating",
        ])
    }

    @Test(arguments: [
        (HvacAction.cooling, "cool"), (.defrosting, "heat"), (.drying, "dry"), (.fan, "fan_only"),
        (.heating, "heat"), (.idle, "off"), (.off, "off"), (.preheating, "heat"),
    ])
    func anActionTakesItsModesColour(action: HvacAction, mode: String) {
        #expect(action.mode == mode)
    }

    @Test func everyActionButOffHasAMarker() {
        #expect(HvacAction.allCases.filter { $0.icon == nil } == [.off])
        #expect(HvacAction.allCases.filter { !$0.isWorking } == [.idle, .off])
    }

    // MARK: - Water heaters

    @Test func aWaterHeatersVocabularyIsTheServers() {
        #expect(WaterHeaterFeature.allCases.map(\.rawValue) == [1, 2, 4, 8])
        #expect(WaterHeaterAwayMode.allCases.map(\.rawValue) == ["on", "off"])
        #expect(WaterHeaterOperationMode.allCases.map(\.rawValue) == [
            "electric", "gas", "heat_pump", "eco", "performance", "high_demand", "off",
        ])
    }

    @Test func aWaterHeatersModesAreListedInTheFrontendsOrder() {
        #expect(WaterHeaterOperationMode.sorted(["off", "eco", "electric"]) == ["electric", "eco", "off"])
        // A mode the app does not know goes last, where the heater put it.
        #expect(WaterHeaterOperationMode.sorted(["turbo", "off", "boost", "gas"]) == ["gas", "off", "turbo", "boost"])
    }

    // MARK: - Valves and lawn mowers

    @Test func aValvesAndAMowersVocabulariesAreTheServers() {
        #expect(ValveFeature.allCases.map(\.rawValue) == [1, 2, 4, 8])
        #expect(LawnMowerFeature.allCases.map(\.rawValue) == [1, 2, 4, 8])
        #expect(LawnMowerState.allCases.map(\.rawValue) == [
            "paused", "mowing", "returning", "docked", "idle", "error", "unavailable",
        ])
    }

    @Test func aValveWithOnlyOpenAndCloseIsASwitch() {
        let simple = ValveRules(state: "open", attributes: ["supported_features": 3])
        #expect(simple.isOpenCloseOnly)
        #expect(!simple.canOpen)
        #expect(simple.canClose)
        let positional = ValveRules(state: "open", attributes: ["supported_features": 15, "current_position": 40])
        #expect(!positional.isOpenCloseOnly)
        #expect(positional.hasButtons)
        #expect(positional.canOpen)
        #expect(positional.canClose)
        #expect(!ValveRules(state: "unavailable", attributes: ["supported_features": 3]).canClose)
    }
}
