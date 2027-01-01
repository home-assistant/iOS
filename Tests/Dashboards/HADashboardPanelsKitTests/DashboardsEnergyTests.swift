import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// The energy configuration's pages on the fixture server: what they read, what saving and
/// removing send, and the words they say.
@MainActor
struct DashboardsEnergyTests {
    private func model() async -> (DashboardEnergyConfigModel<DashboardPanelsPreviewHost>, DashboardsPreviewServer) {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        let model = DashboardEnergyConfigModel(host: host)
        await model.load()
        return (model, host.dashboardsServer)
    }

    @Test func theConfigurationIsReadWithWhatIsWrongAndWhatTheEditorsOffer() async throws {
        let (model, server) = await model()
        let document = try #require(model.document)
        #expect(document.items(in: EnergyConfigGroup(tab: .electricity, kind: .grid)).count == 1)
        #expect(document.items(in: EnergyConfigGroup(tab: .electricity, kind: .device)).count == 3)
        #expect(!model.validation.isEmpty)
        #expect(model.statistics.count == 17)
        #expect(model.forecastEntries.map(\.id) == ["forecast1"])
        #expect(server.requests.first == .energyPreferences)
        #expect(server.requests.last == .configEntries(domain: "forecast_solar", types: ["service"]))
        #expect(Set(server.requests.map(\.command)) == [
            "energy/get_prefs", "energy/validate", "recorder/list_statistic_ids", "energy/info", "config_entries/get",
            "frontend/get_user_data",
        ])
    }

    @Test func aServerThatRefusesIsAFailureToDraw() async {
        let host = DashboardPanelsPreviewHost()
        host.dashboardsServer.refusal = DashboardPanelError(message: "Unauthorized")
        let model = DashboardEnergyConfigModel(host: host)
        await model.load()
        #expect(model.document == nil)
        #expect(model.failure == .some("Unauthorized"))
    }

    @Test func savingSendsTheWholeConfigurationWithTheItemInItsPlace() async throws {
        let (model, server) = await model()
        let group = EnergyConfigGroup(tab: .electricity, kind: .solar)
        let item = try #require(model.document?.items(in: group).first)
        var draft = EnergyConfigDraft(group: group, item: item)
        draft.setText("South roof", for: "name")
        #expect(await model.save(draft) == nil)
        guard case let .saveEnergyPreferences(sent)? = server.requests.last(where: \.changesServer) else {
            Issue.record("Nothing was saved")
            return
        }
        #expect(Set(sent.objectValue?.keys.map { $0 } ?? []) == Set(DashboardsPreviewFixtures.energyPreferences.keys))
        let sources = sent.objectValue?["energy_sources"]?.arrayValue ?? []
        #expect(sources.count == 5)
        #expect(sources[1]["name"] == "South roof")
        // The grid connection goes back with its `null`s.
        #expect(sources[0].objectValue?["stat_compensation"] == .some(.null))
        #expect(model.name(of: try #require(model.document?.items(in: group).first)) == "South roof")
        // What is wrong is asked again once saved.
        #expect(server.requests.last == .validateEnergy)
    }

    @Test func aNewItemIsAddedAndAnItemRemoved() async throws {
        let (model, server) = await model()
        let group = EnergyConfigGroup(tab: .heat, kind: .heat)
        var draft = EnergyConfigDraft(group: group, item: nil)
        draft.setText("sensor.district_heat", for: "stat_energy_from")
        #expect(await model.save(draft) == nil)
        let added = try #require(model.document?.items(in: group).first)
        #expect(added.index == 5)
        #expect(server.energyPreferences["energy_sources"]?.arrayValue?.count == 6)
        #expect(await model.remove(added) == nil)
        #expect(model.document?.items(in: group).isEmpty == true)
        #expect(server.energyPreferences["energy_sources"]?.arrayValue?.count == 5)
    }

    @Test func aRefusedSaveIsSaidAndChangesNothing() async throws {
        let (model, server) = await model()
        let before = model.document
        server.refusal = DashboardPanelError(message: "Invalid statistic")
        let group = EnergyConfigGroup(tab: .water, kind: .water)
        let draft = EnergyConfigDraft(group: group, item: nil)
        #expect(await model.save(draft) == DashboardPanelError(message: "Invalid statistic"))
        #expect(model.document == before)
    }

    @Test func anItemIsCalledByItsNameOrItsStatistics() async throws {
        let (model, _) = await model()
        let gas = try #require(model.document?.items(in: EnergyConfigGroup(tab: .gas, kind: .gas)).first)
        // No name: the name its statistic was recorded with.
        #expect(model.name(of: gas) == "Gas consumption")
        #expect(model.label(ofStatistic: "sensor.nowhere") == "sensor.nowhere")
        let energy = model.statisticItems(
            unitClasses: ["energy"],
            deviceClasses: [],
            excluding: ["nativedemo:grid_import"]
        )
        #expect(energy.count == 7)
        #expect(energy.first?.primary == "Battery charge")
        #expect(model.statisticItems(unitClasses: ["volume_flow_rate"], deviceClasses: [], excluding: []).map(\.id) == [
            "sensor.gas_flow",
        ])
    }

    // MARK: - Words

    @Test func theWordsAreTheFrontendsByItsKeys() {
        let strings = DashboardsEnergyStrings()
        #expect(strings.text("caption") == "Energy")
        #expect(strings.text("tabs.heat") == "Heat")
        #expect(strings.text("nope.nope") == "nope.nope")
        #expect(strings.text("delete_source") == "Are you sure you want to remove this source?")
        #expect(strings.saveFailed("No") == "Failed to save config: No")
        // A word that refers to another is that other's.
        #expect(strings.text("grid.dialog.display_name") == "Display name")
        #expect(strings.text("gas.dialog.cost_tracking") == "Cost tracking")
        #expect(strings.text("fixed_costs.amount_per_period.day", ["amount": "0.45"]) == "0.45 per day")
        #expect(DashboardsEnergyStrings.englishWords.values.allSatisfy { !$0.hasPrefix("[%key") })
        #expect(strings.setupStep(2, 6) == "Step 2 of 6")
    }

    @Test func everyEditorsFieldHasItsWords() {
        let strings = DashboardsEnergyStrings()
        for tab in EnergyConfigFeatures(heatAndFixedCosts: true).tabs {
            for group in EnergyConfigGroup.groups(of: tab) {
                for field in group.fields {
                    #expect(strings.words[field.label] != nil, "\(field.label)")
                    if let helper = field.helper {
                        #expect(strings.words[helper] != nil, "\(helper)")
                        #expect(strings.helper(of: field)?.contains("{unit}") == false, "\(helper)")
                    }
                    if case let .cost(keys) = field.kind {
                        for choice in keys.choices {
                            #expect(!strings.costChoice(choice, keys: keys).contains("."), "\(choice)")
                            #expect(!strings.costLabel(choice, keys: keys).contains(".dialog"), "\(choice)")
                        }
                    }
                }
                let card = strings.card(group)
                for text in [card.title, card.sub, card.add, card.delete, strings.editorTitle(group)] {
                    #expect(!text.contains(".") || text.contains(" "), "\(group): \(text)")
                }
            }
        }
        #expect(strings.card(EnergyConfigGroup(tab: .electricity, kind: .grid)).add == "Add grid connection")
        #expect(strings.card(EnergyConfigGroup(tab: .water, kind: .device)).title == "Individual water devices")
        #expect(strings.editorTitle(EnergyConfigGroup(tab: .gas, kind: .device)) == "Add a gas device")
        #expect(strings.editorTitle(EnergyConfigGroup(tab: .electricity, kind: .solar)) == "Configure solar panels")
        #expect(strings.period(.month) == "Every month")
    }

    @Test func aFieldsHelperListsTheUnitsItTakes() {
        let strings = DashboardsEnergyStrings()
        let field = EnergyConfigGroup(tab: .electricity, kind: .solar).fields[0]
        #expect(
            strings.helper(of: field) == "Pick a sensor which measures solar production in either of "
                + "Wh, kWh, MWh, GWh, cal, kcal, Mcal, Gcal, J, kJ, MJ, GJ."
        )
        #expect(strings.helper(of: EnergyConfigGroup(tab: .electricity, kind: .solar).fields[1]) == nil)
    }

    @Test func anIssueSaysWhatTheServerSaysOfIt() {
        let strings = DashboardsEnergyStrings()
        let issue = EnergyConfigIssue(
            type: "entity_unexpected_unit_energy",
            placeholders: ["energy_units": "Wh, kWh"]
        )
        #expect(strings.title(of: issue) == "Unexpected unit of measurement")
        #expect(
            strings.description(of: issue)
                == "The following entities do not have an expected unit of measurement (either of Wh, kWh):"
        )
        let unknown = EnergyConfigIssue(type: "something_new")
        #expect(strings.title(of: unknown) == "something_new")
        #expect(strings.description(of: unknown) == "")
        #expect(DashboardsEnergyStrings.englishIssues.count == 17)
    }
}
