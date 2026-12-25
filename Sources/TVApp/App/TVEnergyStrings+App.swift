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
        strings.noData = Energy.Graph.noDataPeriod
        strings.nothingNow = Own.nothingNow
        strings.home = Energy.home
        strings.grid = Energy.grid
        strings.solar = Energy.solar
        strings.battery = Energy.battery
        strings.gas = Energy.gas
        strings.water = Energy.water
        strings.used = Own.used
        strings.other = Own.other
        strings.untrackedConsumption = Energy.Phrase.untrackedConsumption
        strings.overReportedConsumption = Energy.Phrase.overReportedConsumption
        strings.solarTotal = Energy.Phrase.solarTotal
        strings.batteryTotal = Energy.Phrase.batteryTotal
        strings.gridTotal = Energy.Phrase.gridTotal
        strings.gasTotal = Energy.Phrase.gasTotal
        strings.waterTotal = Energy.Phrase.waterTotal
        strings.totalCosts = Energy.Phrase.totalCosts
        strings.imported = { Energy.Phrase.namedGridImported($0) }
        strings.exported = { Energy.Phrase.namedGridExported($0) }
        strings.charged = { Energy.Phrase.namedBatteryCharged($0) }
        strings.discharged = { Energy.Phrase.namedBatteryDischarged($0) }
        strings.consumed = { Energy.Phrase.namedGridConsumed($0) }
        strings.production = { Energy.Graph.production($0) }
        strings.untracked = { Energy.Phrase.untracked($0) }
        strings.day = Own.day
        strings.week = Own.week
        strings.month = Own.month
        strings.year = Own.year
        strings.now = Energy.Date.now
        strings.previous = Energy.Date.previous
        strings.next = Energy.Date.next
        strings.compare = Own.compare
        strings.combineSources = Energy.Date.combineSources
        strings.compareInfo = { Energy.Compare.info($0, $1) }
        strings.total = { Energy.Graph.total($0) }
        strings.totalProduced = { Energy.Graph.totalProduced($0) }
        strings.netCost = { Energy.Graph.netCost($0) }
        strings.distributionHint = Own.distributionHint
        strings.returnedToGrid = Own.returned
        strings.netImport = { Energy.Balance.netImport($0) }
        strings.netExport = { Energy.Balance.netExport($0) }
        strings.source = Energy.Table.source
        strings.energy = Energy.Table.energy
        strings.cost = Energy.Table.cost
        strings.previousEnergy = Energy.Table.previousEnergy
        strings.previousCost = Energy.Table.previousCost
        strings.gauge = { text(of: $0) }
        return strings
    }

    private static func text(of gauge: EnergyGaugeText) -> String {
        typealias Gauge = L10n.NativeHome.Energy.Gauge
        return switch gauge {
        case .netReturnedGrid: Gauge.netReturnedGrid
        case .netConsumedGrid: Gauge.netConsumedGrid
        case .gridNeutralityTooltip: Gauge.neutralityTooltip
        case .gridNeutralityColors: Gauge.neutralityColors
        case .gridNeutralityNotCalculated: Gauge.neutralityNotCalculated
        case .selfConsumedSolar: Gauge.selfConsumedSolar
        case .solarConsumedTooltip: Gauge.solarConsumedTooltip
        case .solarConsumedBatteryTooltip: Gauge.solarConsumedBatteryTooltip
        case .notProducedSolar: Gauge.notProducedSolar
        case .solarConsumedNotCalculated: Gauge.solarConsumedNotCalculated
        case .selfSufficiency: Gauge.selfSufficiency
        case .selfSufficiencyTooltip: Gauge.selfSufficiencyTooltip
        case .selfSufficiencyNotCalculated: Gauge.selfSufficiencyNotCalculated
        case .lowCarbonConsumed: Gauge.lowCarbonConsumed
        case .lowCarbonTooltip: Gauge.lowCarbonTooltip
        case .lowCarbonNotCalculated: Gauge.lowCarbonNotCalculated
        case .entityNotFound: Gauge.entityNotFound
        }
    }
}
