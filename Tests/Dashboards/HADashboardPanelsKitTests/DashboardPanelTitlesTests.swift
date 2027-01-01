@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// The words each of the runtime's vocabularies takes on the pages: every case, in English.
///
/// A whole table per vocabulary, so a case that picks up a neighbour's string fails here.
struct DashboardPanelTitlesTests {
    private let strings = DashboardPanelStrings()

    @Test func historyRanges() {
        let titles = Dictionary(uniqueKeysWithValues: HistoryRange.allCases.map { ($0, $0.title(strings)) })

        #expect(titles == [
            .lastHour: "Last hour",
            .last12Hours: "Last 12 hours",
            .last24Hours: "Last 24 hours",
            .today: "Today",
            .yesterday: "Yesterday",
            .thisWeek: "This week",
            .thisMonth: "This month",
            .thisYear: "This year",
            .last7Days: "Last 7 days",
            .last30Days: "Last 30 days",
        ])
    }

    @Test func energyRangePresets() {
        let titles = Dictionary(uniqueKeysWithValues: EnergyRangePreset.allCases.map { ($0, $0.title(strings)) })

        #expect(titles == [
            .today: "Today",
            .yesterday: "Yesterday",
            .thisWeek: "This week",
            .thisMonth: "This month",
            .thisQuarter: "This quarter",
            .thisYear: "This year",
            .last7Days: "Last 7 days",
            .last30Days: "Last 30 days",
            .last365Days: "Last 365 days",
            .last12Months: "Last 12 months",
        ])
    }

    @Test func energyViews() {
        let titles = Dictionary(uniqueKeysWithValues: EnergyViewPath.allCases.map { ($0, $0.title(strings)) })

        #expect(titles == [
            .overview: "Summary",
            .electricity: "Electricity",
            .gas: "Gas",
            .water: "Water",
            .now: "Now",
            .setup: strings.energyNotSetUp,
        ])
    }

    @Test func energyCardTitles() {
        let titles = Dictionary(uniqueKeysWithValues: EnergyCardTitle.allCases.map { ($0, $0.text(strings)) })

        #expect(titles == [
            .distribution: "Energy distribution",
            .sourcesTable: "Totals",
            .powerSourcesGraph: "Power profile",
            .usageGraph: "Electricity",
            .gasGraph: "Gas consumption",
            .waterGraph: "Water consumption",
            .gridBalance: "Grid energy balance",
            .gridNeutralityGauge: "Net imported from the grid",
            .solarConsumedGauge: "Self-consumed solar energy",
            .selfSufficiencyGauge: "Self-sufficiency",
            .carbonConsumedGauge: "Low-carbon electricity consumed",
            .solarGraph: "Solar production",
            .devicesDetailGraph: "Individual devices detail",
            .devicesGraph: "Individual devices",
            .sankey: "Energy flow",
            .gasSankey: "Gas flow",
            .waterSankey: "Water flow",
            .powerSankey: "Current power flow",
            .waterFlowSankey: "Current water flow",
            .gasFlowSankey: "Current gas flow",
        ])
    }

    @Test func energyGaugeTexts() {
        let texts = Dictionary(uniqueKeysWithValues: EnergyGaugeText.allCases.map { ($0, $0.text(strings)) })

        #expect(texts == [
            .netReturnedGrid: strings.energyGaugeNetReturnedGrid,
            .netConsumedGrid: strings.energyGaugeNetConsumedGrid,
            .gridNeutralityTooltip: strings.energyGaugeNeutralityTooltip,
            .gridNeutralityColors: strings.energyGaugeNeutralityColors,
            .gridNeutralityNotCalculated: strings.energyGaugeNeutralityNotCalculated,
            .selfConsumedSolar: strings.energyGaugeSelfConsumedSolar,
            .solarConsumedTooltip: strings.energyGaugeSolarConsumedTooltip,
            .solarConsumedBatteryTooltip: strings.energyGaugeSolarConsumedBatteryTooltip,
            .notProducedSolar: strings.energyGaugeNotProducedSolar,
            .solarConsumedNotCalculated: strings.energyGaugeSolarConsumedNotCalculated,
            .selfSufficiency: strings.energyGaugeSelfSufficiency,
            .selfSufficiencyTooltip: strings.energyGaugeSelfSufficiencyTooltip,
            .selfSufficiencyNotCalculated: strings.energyGaugeSelfSufficiencyNotCalculated,
            .lowCarbonConsumed: strings.energyGaugeLowCarbonConsumed,
            .lowCarbonTooltip: strings.energyGaugeLowCarbonTooltip,
            .lowCarbonNotCalculated: strings.energyGaugeLowCarbonNotCalculated,
            .entityNotFound: strings.energyGaugeEntityNotFound,
        ])
        // Each says something different.
        #expect(Set(texts.values).count == EnergyGaugeText.allCases.count)
    }

    @Test func energyPhrasesAroundAName() {
        let texts = Dictionary(uniqueKeysWithValues: EnergyPhrase.allCases.map {
            ($0, $0.text(name: "Meter", strings: strings))
        })

        #expect(texts == [
            .grid: "Grid",
            .solar: "Solar",
            .battery: "Battery",
            .gas: "Gas",
            .water: "Water",
            .namedGridImported: "Meter imported",
            .namedGridExported: "Meter exported",
            .namedBatteryCharged: "Meter charged",
            .namedBatteryDischarged: "Meter discharged",
            .solarTotal: "Solar total",
            .batteryTotal: "Battery total",
            .gridTotal: "Grid total",
            .gasTotal: "Gas total",
            .waterTotal: "Water total",
            .totalCosts: "Total costs",
            .namedGridConsumed: "Meter consumed",
            .combinedFromGrid: "Grid",
            .consumedSolar: "Solar",
            .consumedBattery: "Battery",
            .untrackedConsumption: "Untracked consumption",
            .overReportedConsumption: "Over-reported consumption",
            .untracked: "Meter (untracked)",
        ])
    }

    @Test func aPhraseWithoutANameLeavesItsPlaceEmpty() {
        #expect(EnergyPhrase.namedGridImported.text(name: nil, strings: strings) == " imported")
    }
}
