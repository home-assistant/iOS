import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// The parts of the energy configuration besides its cards: the meters it suggests, what the
/// server's version lets it keep, and the diagnostics.
@MainActor
struct DashboardsEnergyMetersTests {
    private func model(
        version: String? = nil,
        userData: HADashboardValue? = nil
    ) async -> (DashboardEnergyConfigModel<DashboardPanelsPreviewHost>, DashboardsPreviewServer) {
        let host = DashboardPanelsPreviewHost(context: EnergyMeterFixtures.context)
        host.systemServer.version = version
        host.dashboardsServer.statisticIds = EnergyMeterFixtures.statisticIds
        host.dashboardsServer.userData["energy"] = userData
        let model = DashboardEnergyConfigModel(host: host)
        await model.load()
        return (model, host.dashboardsServer)
    }

    private func dismissed(_ server: DashboardsPreviewServer) -> [String] {
        EnergyMeterSuggestion.dismissed(from: server.userData["energy"])
    }

    @Test func heatAndFixedCostsNeedAServerThatKeepsThem() async {
        #expect(await model(version: "2026.12.3").0.features.tabs == [.electricity, .gas, .water])
        #expect(await model(version: "2027.1.0").0.features.tabs == [.electricity, .gas, .water, .heat])
    }

    @Test func metersThatAreNotConfiguredAreSuggestedOnTheirTab() async {
        let (model, _) = await model()
        // The daily meter is made of a configured one, so it is not suggested.
        #expect(model.suggestions(on: .electricity).offered.map(\.id) == [
            "sensor.coffee_machine_energy", "sensor.dishwasher_energy", "sensor.dryer_energy",
            "sensor.freezer_energy", "sensor.heat_pump_energy", "sensor.washing_machine_energy",
        ])
        #expect(model.suggestions(on: .gas).offered.map(\.id) == ["sensor.boiler_gas"])
        #expect(model.suggestions(on: .water).offered.map(\.id) == ["sensor.garden_water"])
        #expect(model.suggestions(on: .heat).offered.isEmpty)
        #expect(model.suggestions(on: .electricity).dismissed.isEmpty)
        #expect(!model.hasFailedSuggestions)
        #expect(model.areaName(ofStatistic: "sensor.coffee_machine_energy") != nil)
        #expect(model.areaName(ofStatistic: "sensor.nowhere") == nil)
    }

    @Test func aDismissedMeterIsKeptForTheUserAndCanBeRestored() async {
        let (model, server) = await model(userData: ["dismissed_suggestions": ["sensor.gone", "sensor.dryer_energy"]])
        #expect(model.suggestions(on: .electricity).dismissed.map(\.id) == ["sensor.dryer_energy"])
        #expect(await model.dismiss(["sensor.boiler_gas"]) == nil)
        // One that no longer exists is forgotten.
        #expect(dismissed(server) == ["sensor.dryer_energy", "sensor.boiler_gas"])
        #expect(model.suggestions(on: .gas).offered.isEmpty)
        #expect(await model.restore("sensor.dryer_energy") == nil)
        #expect(dismissed(server) == ["sensor.boiler_gas"])
        #expect(model.suggestions(on: .electricity).offered.count == 6)
    }

    @Test func twoQuickDismissalsAreBothKept() async {
        let (model, server) = await model()
        async let first = model.dismiss(["sensor.boiler_gas"])
        async let second = model.dismiss(["sensor.garden_water"])
        let errors = await [first, second]
        #expect(errors == [nil, nil])
        #expect(Set(dismissed(server)) == ["sensor.boiler_gas", "sensor.garden_water"])
    }

    @Test func aRefusedDismissalChangesNothingAndAFailedReadIsSaid() async {
        let (model, server) = await model()
        server.refusal = DashboardPanelError(message: "No")
        #expect(await model.dismiss(["sensor.boiler_gas"]) == DashboardPanelError(message: "No"))
        #expect(model.suggestions(on: .gas).offered.count == 1)
        await model.loadSuggestions()
        #expect(model.hasFailedSuggestions)
        #expect(model.suggestions(on: .gas).offered.isEmpty)
        server.refusal = nil
        await model.loadSuggestions()
        #expect(!model.hasFailedSuggestions)
        #expect(model.suggestions(on: .gas).offered.count == 1)
    }

    @Test func aSuggestedMeterIsAddedFromItsFilledInEditor() async throws {
        let (model, _) = await model()
        let draft = EnergyConfigDraft(adding: "sensor.boiler_gas", as: .gasDevice)
        #expect(await model.save(draft) == nil)
        let group = EnergyConfigGroup(tab: .gas, kind: .device)
        #expect(model.document?.items(in: group).map(\.value["stat_consumption"]?.stringValue) == ["sensor.boiler_gas"])
        #expect(model.suggestions(on: .gas).offered.isEmpty)
    }

    @Test func theDiagnosticsHaveTheConfigurationAndWhatItsStatisticsAre() async throws {
        let (model, _) = await model(version: "2027.1.0")
        #expect(await model.save(EnergyConfigDraft(adding: "sensor.coffee_machine_energy", as: .device)) == nil)
        let url = try #require(await model.diagnosticsFile())
        #expect(url.lastPathComponent == "energy_diagnostics.json")
        let content = try JSONSerialization.jsonObject(with: Data(contentsOf: url))
        let value = HADashboardValue(any: content)
        #expect(value["version"] == "2027.1.0")
        #expect(value["preferences"]?["energy_sources"]?.arrayValue?.count == 5)
        #expect(value["issues"]?["energy_sources"] != nil)
        #expect(value["info"] != nil)
        #expect(value["metadata"]?["nativedemo:grid_import"]?["unit_class"] == "energy")
        // Only the statistics the configuration names.
        #expect(value["metadata"]?["sensor.boiler_gas"] == nil)
        let id = "sensor.coffee_machine_energy"
        #expect(value["entities"]?[id]?["platform"] == "shelly")
        #expect(value["states"]?[id]?["state"] == "1.2")
        #expect(value["states"]?[id]?["attributes"]?["state_class"] == "total_increasing")
        #expect(value["states"]?["nativedemo:grid_import"] == nil)
    }

    @Test func everySlotAndCustomizedViewHasItsWords() {
        let strings = DashboardsEnergyStrings()
        for slot in EnergySuggestionSlot.allCases {
            #expect(!strings.slot(slot).contains("."), "\(slot)")
        }
        #expect(strings.suggestionsTitle(1) == "1 meter isn't in your energy dashboard yet")
        #expect(strings.suggestionsTitle(4) == "4 meters aren't in your energy dashboard yet")
        #expect(strings.showDismissedMeters(2) == "Show dismissed meters (2)")
        #expect(strings.text("suggestions.show_more", ["count": "3"]) == "Show 3 more")
    }
}
