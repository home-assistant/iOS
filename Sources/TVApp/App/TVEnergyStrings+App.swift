import Shared

extension TVEnergyStrings {
    /// The words of the energy cards, in the app's language: those of the iPhone app's energy dashboard, and a
    /// few of the TV's own.
    static var app: TVEnergyStrings {
        typealias Energy = L10n.NativeHome.Energy
        typealias Own = L10n.TvApp.Energy
        var strings = TVEnergyStrings()
        strings.notSetUp = Own.notSetUp
        strings.failed = Energy.failed
        strings.noData = FrontendStrings.uiPanelLovelaceCardsEnergyNoDataPeriod
        strings.nothingNow = Own.nothingNow
        strings.home = FrontendStrings.uiPanelLovelaceEditorCardEnergySourcesTableTypeOptionsHome
        strings.grid = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionGrid
        strings.solar = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionSolar
        strings.battery = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionBattery
        strings.gas = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionGas
        strings.water = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionWater
        strings.used = Own.used
        strings.other = Own.other
        strings.untrackedConsumption = FrontendStrings
            .uiPanelLovelaceCardsEnergyEnergyDevicesDetailGraphUntrackedConsumption
        strings.overReportedConsumption = FrontendStrings
            .uiPanelLovelaceCardsEnergyEnergyDevicesDetailGraphOverReportedConsumption
        strings.solarTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableSolarTotal
        strings.batteryTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableBatteryTotal
        strings.gridTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableGridTotal
        strings.gasTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableGasTotal
        strings.waterTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableWaterTotal
        strings.totalCosts = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableTotalCosts
        strings.imported = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableNamedGridImported,
            ["name": $0]
        ) }
        strings.exported = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableNamedGridExported,
            ["name": $0]
        ) }
        strings.charged = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableNamedBatteryCharged,
            ["name": $0]
        ) }
        strings.discharged = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableNamedBatteryDischarged,
            ["name": $0]
        ) }
        strings.consumed = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergyUsageGraphNamedGridConsumed,
            ["name": $0]
        ) }
        strings.production = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySolarGraphProduction,
            ["name": $0]
        ) }
        strings.untracked = { Energy.Phrase.untracked($0) }
        strings.day = Own.day
        strings.week = Own.week
        strings.month = Own.month
        strings.year = Own.year
        strings.now = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorNow
        strings.previous = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorPrevious
        strings.next = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorNext
        strings.compare = Own.compare
        strings.combineSources = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorCombineSources
        strings.compareInfo = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergyCompareInfo,
            ["start": $0, "end": $1]
        ) }
        strings.total = { Energy.Graph.total($0) }
        strings.totalProduced = { Energy.Graph.totalProduced($0) }
        strings.netCost = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergyUsageGraphTotalCost,
            ["cost": $0]
        ) }
        strings.distributionHint = Own.distributionHint
        strings.returnedToGrid = Own.returned
        strings.netImport = { Energy.Balance.netImport($0) }
        strings.netExport = { Energy.Balance.netExport($0) }
        strings.source = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableSource
        strings.energy = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableEnergy
        strings.cost = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableCost
        strings.previousEnergy = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTablePreviousEnergy
        strings.previousCost = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTablePreviousCost
        strings.gauge = { text(of: $0) }
        return strings
    }

    private static func text(of gauge: EnergyGaugeText) -> String {
        switch gauge {
        case .netReturnedGrid: FrontendStrings.uiPanelLovelaceCardsEnergyGridNeutralityGaugeNetReturnedGrid
        case .netConsumedGrid: FrontendStrings.uiPanelLovelaceCardsEnergyGridNeutralityGaugeNetConsumedGrid
        case .gridNeutralityTooltip: FrontendStrings.uiPanelLovelaceCardsEnergyGridNeutralityGaugeEnergyDependency
        case .gridNeutralityColors: FrontendStrings.uiPanelLovelaceCardsEnergyGridNeutralityGaugeColorExplain
        case .gridNeutralityNotCalculated: FrontendStrings
            .uiPanelLovelaceCardsEnergyGridNeutralityGaugeGridNeutralityNotCalculated
        case .selfConsumedSolar: FrontendStrings.uiPanelLovelaceCardsEnergySolarConsumedGaugeSelfConsumedSolarEnergy
        case .solarConsumedTooltip: FrontendStrings
            .uiPanelLovelaceCardsEnergySolarConsumedGaugeCardIndicatesSolarEnergyUsed
        case .solarConsumedBatteryTooltip: FrontendStrings
            .uiPanelLovelaceCardsEnergySolarConsumedGaugeCardIndicatesSolarEnergyUsedChargeHomeBat
        case .notProducedSolar: FrontendStrings.uiPanelLovelaceCardsEnergySolarConsumedGaugeNotProducedSolarEnergy
        case .solarConsumedNotCalculated: FrontendStrings
            .uiPanelLovelaceCardsEnergySolarConsumedGaugeSelfConsumedSolarCouldNotCalc
        case .selfSufficiency: FrontendStrings.uiPanelLovelaceCardsEnergySelfSufficiencyGaugeSelfSufficiencyQuota
        case .selfSufficiencyTooltip: FrontendStrings
            .uiPanelLovelaceCardsEnergySelfSufficiencyGaugeCardIndicatesSelfSufficiencyQuota
        case .selfSufficiencyNotCalculated: FrontendStrings
            .uiPanelLovelaceCardsEnergySelfSufficiencyGaugeSelfSufficiencyCouldNotCalc
        case .lowCarbonConsumed: FrontendStrings.uiPanelLovelaceCardsEnergyCarbonConsumedGaugeLowCarbonEnergyConsumed
        case .lowCarbonTooltip: FrontendStrings.uiPanelLovelaceCardsEnergyCarbonConsumedGaugeCardIndicatesEnergyUsed
        case .lowCarbonNotCalculated: FrontendStrings
            .uiPanelLovelaceCardsEnergyCarbonConsumedGaugeLowCarbonEnergyNotCalculated
        case .entityNotFound: FrontendStrings.uiPanelLovelaceEditorHeadingBadgesEntityNotFound
        }
    }
}
