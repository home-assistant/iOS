import Foundation
@testable import HADashboardRuntime
import Testing

/// The tabs and cards the energy dashboard's strategy generates.
struct EnergyDashboardStrategyTests {
    @Test func nothingSetUpIsTheSetupWizard() {
        let views = EnergyDashboardStrategy.views(preferences: EnergyDashboardPreferences())
        #expect(views.map(\.path) == [.setup])
        #expect(views[0].cardsInOneColumn == [.setupWizard])
        #expect(!views[0].showsDateSelection)
        #expect(EnergyDashboardStrategy.views(preferences: nil).map(\.path) == [.setup])
    }

    @Test func electricityAloneIsOneTabWithASidebar() {
        let views = EnergyDashboardStrategy.views(preferences: EnergyFixtures.gridSolarBattery)
        #expect(views.map(\.path) == [.electricity])
        let view = views[0]
        let gauges: [EnergyGaugeKind] = [.gridNeutrality, .solarConsumed, .selfSufficiency, .carbonConsumed]
        #expect(view.sidebar == [.distribution, .gridBalance, .gaugeGrid(gauges, columns: 2)])
        #expect(view.sections.map(\.onlyOnSmallScreens) == [true, true, true, false])
        #expect(view.sections[2].cards == gauges.map { EnergyPlacedCard(.gauge($0), width: .columns(6)) })
        #expect(view.sections[3].columnSpan == 3)
        #expect(view.sections[3].cards.map(\.card) == [
            .compare,
            .usageGraph(combine: nil),
            .solarGraph(combine: nil),
            .sourcesTable(types: [.grid, .solar, .battery, .home], onlyTotals: false, combine: nil),
        ])
        #expect(view.sections[3].cards.allSatisfy { $0.width == .columns(36) })
        #expect(view.showsDateSelection)
        #expect(!view.showsCombineSourcesToggle)
        #expect(view.cardsWithSidebar.first == .compare)
        #expect(view.cardsInOneColumn.first == .distribution)
    }

    @Test func severalKindsAddTheSummaryFirst() {
        let preferences = EnergyDashboardPreferences(
            sources: [
                .grid(EnergyGridSource(importStatistic: "grid.in")),
                .solar(EnergySolarSource(statistic: "solar", rateStatistic: "solar.power")),
                .gas(EnergyResourceSource(statistic: "gas")),
            ],
            waterDevices: [.init(statistic: "shower")]
        )
        let views = EnergyDashboardStrategy.views(preferences: preferences)
        #expect(views.map(\.path) == [.overview, .electricity, .gas, .water, .now])

        let overview = views[0]
        #expect(overview.maxColumns == 3)
        #expect(overview.isDense)
        #expect(overview.sections.first == EnergyDashboardSection(
            [EnergyPlacedCard(.compare, width: .full)],
            columnSpan: 3
        ))
        #expect(overview.cardsInOneColumn == [
            .compare,
            .distribution,
            .sourcesTable(types: nil, onlyTotals: true, combine: nil),
            .powerSourcesGraph(combine: true, showsLegend: false),
            .usageGraph(combine: true),
            .gasGraph(combine: true),
            .waterSankey(groupByFloorAndArea: true),
        ])

        let gas = views[2]
        #expect(gas.sections == [EnergyDashboardSection(
            [
                EnergyPlacedCard(.compare, width: .columns(36)),
                EnergyPlacedCard(.gasGraph(combine: nil), width: .columns(24)),
                EnergyPlacedCard(.sourcesTable(types: [.gas], onlyTotals: false, combine: nil), width: .columns(12)),
            ],
            columnSpan: 3
        )])

        let water = views[3]
        #expect(water.cardsInOneColumn == [.compare, .waterSankey(groupByFloorAndArea: true)])

        let now = views[4]
        #expect(now.badges == [.powerTotal])
        #expect(now.cardsInOneColumn == [.powerSourcesGraph(combine: nil, showsLegend: true)])
        #expect(!now.showsDateSelection)
        #expect(now.path.collectionKey == "energy_dashboard_now")
    }

    @Test func aTabWhoseCardsAreAllHiddenIsDropped() {
        let preferences = EnergyDashboardPreferences(sources: [
            .grid(EnergyGridSource(importStatistic: "grid.in")),
            .gas(EnergyResourceSource(statistic: "gas")),
        ])
        let electricity = EnergyCardKey.allCases.filter { $0.view == .electricity && $0.isApplicable(to: preferences) }
        #expect(electricity == [
            .electricityDistribution, .electricityCarbonConsumedGauge, .electricityUsageGraph, .electricitySourcesTable,
        ])
        let hidden = electricity.map(\.rawValue)
        #expect(EnergyDashboardStrategy.views(preferences: preferences, hiddenCards: hidden).map(\.path) == [
            .overview, .gas,
        ])
        // Hiding everything keeps every tab.
        let everything = EnergyCardKey.allCases.map(\.rawValue)
        #expect(EnergyDashboardStrategy.views(preferences: preferences, hiddenCards: everything).map(\.path) == [
            .overview, .electricity, .gas,
        ])
        let overview = EnergyDashboardStrategy.view(
            .overview,
            preferences: preferences,
            hiddenCards: ["overview.energy-distribution"]
        )
        #expect(!overview.cardsInOneColumn.contains(.distribution))
    }

    @Test func aKindSetUpTwiceOffersCombiningIt() {
        let preferences = EnergyDashboardPreferences(sources: [
            .grid(EnergyGridSource(importStatistic: "a")),
            .grid(EnergyGridSource(importStatistic: "b")),
            .gas(EnergyResourceSource(statistic: "gas")),
        ])
        #expect(EnergyDashboardStrategy.view(.electricity, preferences: preferences).showsCombineSourcesToggle)
        #expect(!EnergyDashboardStrategy.view(.gas, preferences: preferences).showsCombineSourcesToggle)
        #expect(preferences.hasCombinableSources())
        #expect(!preferences.hasCombinableSources([.gas, .solar]))
        #expect(preferences.effectiveCombineSources(true) == true)
        #expect(
            EnergyDashboardPreferences(sources: [.gas(EnergyResourceSource(statistic: "gas"))])
                .effectiveCombineSources(true) == nil
        )
    }

    @Test func theNowViewHasBadgesForLiveFlowsAndBatteries() {
        let preferences = EnergyDashboardPreferences(
            sources: [
                .battery(EnergyBatterySource(rateStatistic: "a.power", stateOfChargeEntity: "sensor.a", name: "A")),
                .battery(EnergyBatterySource(stateOfChargeEntity: "sensor.b", name: "B")),
                .water(EnergyResourceSource(statistic: "water", rateStatistic: "water.rate")),
            ],
            devices: [.init(statistic: "tv", rateStatistic: "tv.power")]
        )
        let now = EnergyDashboardStrategy.view(.now, preferences: preferences)
        #expect(now.badges == [
            .powerTotal,
            .waterTotal,
            .batteryStateOfCharge(entity: "sensor.a", name: "A", showsName: true),
            .batteryStateOfCharge(entity: "sensor.b", name: "B", showsName: true),
        ])
        #expect(now.cardsInOneColumn == [
            .powerSourcesGraph(combine: nil, showsLegend: true),
            .powerSankey(groupByFloorAndArea: true),
        ])
    }

    @Test func theCardKeysAreTheFrontendsCatalog() {
        #expect(EnergyCardKey.allCases.count == 28)
        #expect(Set(EnergyCardKey.allCases.map(\.view)) == [.overview, .electricity, .gas, .water, .now])
        #expect(EnergyCardKey.overviewWaterGraph.title.rawValue == "ui.panel.energy.cards.energy_water_graph_title")
        #expect(EnergyViewPath.allCases.map(\.titleKey) == [
            "ui.panel.energy.title.overview",
            "ui.panel.energy.title.electricity",
            "ui.panel.energy.title.gas",
            "ui.panel.energy.title.water",
            "ui.panel.energy.title.now",
            nil,
        ])
        #expect(EnergyViewPath.allCases.map(\.configurationTab) == [
            "electricity", "electricity", "gas", "water", "electricity", "electricity",
        ])
        #expect(EnergyGaugeKind.allCases.map(\.cardKey.rawValue) == [
            "electricity.energy-grid-neutrality-gauge",
            "electricity.energy-solar-consumed-gauge",
            "electricity.energy-self-sufficiency-gauge",
            "electricity.energy-carbon-consumed-gauge",
        ])
        #expect(EnergyCard.gauge(.solarConsumed).title == nil)
        #expect(EnergyCard.energySankey(groupByFloorAndArea: true).title == .sankey)
    }
}
