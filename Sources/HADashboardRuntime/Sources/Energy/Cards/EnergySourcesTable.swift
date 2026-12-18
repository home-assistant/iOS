import Foundation

/// The rows of the "Totals" card, in the frontend's order: home, solar, battery, grid, gas,
/// water, each kind with its total, then the total cost when there are costs of two kinds.
public struct EnergySourcesTable: Equatable, Sendable {
    public let rows: [EnergySourcesTableRow]
    /// Whether the cost column is drawn: some source shown is priced.
    public let showsCosts: Bool
    /// Whether each cell has a second line for the compared stretch.
    public let showsCompare: Bool

    public init(rows: [EnergySourcesTableRow], showsCosts: Bool, showsCompare: Bool) {
        self.rows = rows
        self.showsCosts = showsCosts
        self.showsCompare = showsCompare
    }

    /// - Parameters:
    ///   - types: The kinds of source the card shows, all when `nil`.
    ///   - onlyTotals: Shows the total of each kind alone, with a bullet, as the Summary does.
    ///   - combine: Puts the sources of a kind set up more than once into one row: the card's own
    ///     setting, else the collection's, else off. Has no effect with `onlyTotals`.
    ///   - gasUnit: The unit gas is fetched in, and `waterUnit` water's.
    public init(
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges,
        compareChanges: EnergyChanges? = nil,
        info: EnergyInfo = EnergyInfo(),
        types: [EnergySourceKind]? = nil,
        onlyTotals: Bool = false,
        combine: Bool = false,
        gasUnit: String = "m³",
        waterUnit: String = "L"
    ) {
        var builder = Builder(
            changes: changes,
            compareChanges: compareChanges,
            onlyTotals: onlyTotals,
            combine: combine && !onlyTotals
        )
        let shown = { (kind: EnergySourceKind) in types?.contains(kind) ?? true }
        let grid = shown(.grid) ? preferences.gridSources : []
        let gas = shown(.gas) ? preferences.gasSources : []
        let water = shown(.water) ? preferences.waterSources : []
        let solar = shown(.solar) ? preferences.solarSources : []
        let batteries = shown(.battery) ? preferences.batterySources : []
        let homes = shown(.home) ? preferences.homeSources : []

        for (index, home) in homes.enumerated() {
            let data = builder.extract(home.statistic, cost: nil)
            if data.hasData {
                builder.row(
                    .home,
                    index,
                    home.statistic,
                    data,
                    cost: false,
                    label: home.name.map(EnergyLabel.name) ?? .locationName,
                    unit: "kWh"
                )
            }
        }
        builder.simple(.solar, solar.map { ($0.statistic, $0.name, nil) }, total: .solarTotal, unit: "kWh")
        builder.batteries(batteries)
        builder.grid(grid, info: info)
        builder.simple(
            .gas,
            gas.map { ($0.statistic, $0.name, $0.costStatistic ?? info.costSensors[$0.statistic]) },
            total: .gasTotal,
            unit: gasUnit
        )
        builder.simple(
            .water,
            water.map { ($0.statistic, $0.name, $0.costStatistic ?? info.costSensors[$0.statistic]) },
            total: .waterTotal,
            unit: waterUnit
        )
        if [builder.gasHasCosts, builder.waterHasCosts, builder.hasGridCost].filter({ $0 }).count > 1 {
            builder.rows.append(EnergySourcesTableRow(
                category: nil,
                colorIndex: nil,
                label: .phrase(.totalCosts),
                isTotal: true,
                energy: nil,
                cost: builder.gasCosts.current + builder.gridCost.current + builder.waterCosts.current,
                compareCost: builder.comparing
                    ? builder.gasCosts.compare + builder.gridCost.compare + builder.waterCosts.compare : nil,
                unit: ""
            ))
        }

        self.init(
            rows: builder.rows,
            showsCosts: grid.contains(where: \.hasCosts) || gas.contains(where: \.hasCosts)
                || water.contains(where: \.hasCosts),
            showsCompare: compareChanges != nil
        )
    }
}

extension EnergySourcesTable {
    private struct StatisticData {
        var hasData: Bool
        var energy: Double
        var compareEnergy: Double
        var cost: Double
        var compareCost: Double
    }

    private struct Pair {
        var current = 0.0
        var compare = 0.0
    }

    /// Builds the rows in order, keeping the running totals the frontend keeps while it renders.
    private struct Builder {
        let changes: EnergyChanges
        let compareChanges: EnergyChanges?
        let onlyTotals: Bool
        let combine: Bool
        var rows: [EnergySourcesTableRow] = []
        var gasHasCosts = false
        var waterHasCosts = false
        var hasGridCost = false
        var gasCosts = Pair()
        var waterCosts = Pair()
        var gridCost = Pair()

        init(changes: EnergyChanges, compareChanges: EnergyChanges?, onlyTotals: Bool, combine: Bool) {
            self.changes = changes
            self.compareChanges = compareChanges
            self.onlyTotals = onlyTotals
            self.combine = combine
        }

        var comparing: Bool {
            compareChanges != nil
        }

        func extract(_ statistic: String, cost costStatistic: String?) -> StatisticData {
            let energy = changes.growth(statistic)
            let compareEnergy = compareChanges?.growth(statistic)
            let cost = costStatistic.flatMap { changes.growth($0) } ?? 0
            let compareCost = costStatistic.flatMap { compareChanges?.growth($0) } ?? 0
            return StatisticData(
                hasData: !(energy == nil && (!comparing || compareEnergy == nil)),
                energy: energy ?? 0,
                compareEnergy: compareEnergy ?? 0,
                cost: cost,
                compareCost: compareCost
            )
        }

        func sum(_ statistics: [String]) -> StatisticData {
            statistics.reduce(StatisticData(hasData: false, energy: 0, compareEnergy: 0, cost: 0, compareCost: 0)) {
                let data = extract($1, cost: nil)
                return StatisticData(
                    hasData: $0.hasData || data.hasData,
                    energy: $0.energy + data.energy,
                    compareEnergy: $0.compareEnergy + data.compareEnergy,
                    cost: 0,
                    compareCost: 0
                )
            }
        }

        func combines(_ count: Int) -> Bool {
            combine && count > 1
        }

        // swiftlint:disable:next function_parameter_count
        mutating func row(
            _ category: EnergySourcesTableCategory,
            _ index: Int,
            _ statistic: String,
            _ data: StatisticData,
            cost hasCost: Bool,
            label: EnergyLabel?,
            unit: String,
            sign: Double = 1,
            moreInfo: Bool = true
        ) {
            rows.append(EnergySourcesTableRow(
                category: category,
                colorIndex: index,
                label: label ?? .statistic(statistic),
                energy: sign * data.energy,
                compareEnergy: comparing ? sign * data.compareEnergy : nil,
                cost: hasCost ? sign * data.cost : nil,
                compareCost: hasCost && comparing ? sign * data.compareCost : nil,
                unit: unit,
                moreInfoEntity: moreInfo && !statistic.contains(":") ? statistic : nil
            ))
        }

        /// A total, or a row of combined sources: with a bullet it is drawn like a source row.
        mutating func total(
            _ category: EnergySourcesTableCategory,
            label: EnergyLabel,
            energy: Pair,
            cost: Pair?,
            unit: String,
            bullet: Bool
        ) {
            rows.append(EnergySourcesTableRow(
                category: category,
                colorIndex: bullet ? 0 : nil,
                label: label,
                isTotal: !bullet,
                energy: energy.current,
                compareEnergy: comparing ? energy.compare : nil,
                cost: cost?.current,
                compareCost: comparing ? cost?.compare : nil,
                unit: unit
            ))
        }

        /// Solar, gas or water: a row per source, then the kind's total.
        mutating func simple(
            _ category: EnergySourcesTableCategory,
            _ sources: [(statistic: String, name: String?, cost: String?)],
            total: EnergyPhrase,
            unit: String
        ) {
            var energy = Pair()
            var costs = Pair()
            var hasCosts = false
            let combined = combines(sources.count)
            for (index, source) in sources.enumerated() {
                let data = extract(source.statistic, cost: source.cost)
                if !data.hasData, data.cost == 0, data.compareCost == 0 {
                    continue
                }
                energy.current += data.energy
                energy.compare += data.compareEnergy
                if source.cost != nil {
                    hasCosts = true
                    costs.current += data.cost
                    costs.compare += data.compareCost
                }
                if onlyTotals || combined {
                    continue
                }
                row(
                    category,
                    index,
                    source.statistic,
                    data,
                    cost: source.cost != nil,
                    label: source.name.map(EnergyLabel.name),
                    unit: unit
                )
            }
            switch category {
            case .gas:
                gasHasCosts = hasCosts
                gasCosts = costs
            case .water:
                waterHasCosts = hasCosts
                waterCosts = costs
            default:
                break
            }
            if !sources.isEmpty {
                self.total(
                    category,
                    label: .phrase(total),
                    energy: energy,
                    cost: hasCosts ? costs : nil,
                    unit: unit,
                    bullet: onlyTotals || combined
                )
            }
        }

        mutating func batteries(_ batteries: [EnergyBatterySource]) {
            var total = Pair()
            var discharged: Pair?
            var charged: Pair?
            let combined = combines(batteries.count)
            for (index, battery) in batteries.enumerated() {
                let charge = battery.chargeStatistics
                let discharge = battery.dischargeStatistics
                let out = sum(discharge)
                let into = sum(charge)
                if !out.hasData, !into.hasData {
                    continue
                }
                total.current += out.energy - into.energy
                total.compare += out.compareEnergy - into.compareEnergy
                if onlyTotals {
                    continue
                }
                if combined {
                    discharged = Pair(
                        current: (discharged?.current ?? 0) + out.energy,
                        compare: (discharged?.compare ?? 0) + out.compareEnergy
                    )
                    charged = Pair(
                        current: (charged?.current ?? 0) - into.energy,
                        compare: (charged?.compare ?? 0) - into.compareEnergy
                    )
                    continue
                }
                let name = battery.label
                row(
                    .batteryOut,
                    index,
                    discharge.first ?? "",
                    out,
                    cost: false,
                    label: name.map { .phrased(.namedBatteryDischarged, name: $0) },
                    unit: "kWh",
                    moreInfo: discharge.count == 1
                )
                row(
                    .batteryIn,
                    index,
                    charge.first ?? "",
                    into,
                    cost: false,
                    label: name.map { .phrased(.namedBatteryCharged, name: $0) },
                    unit: "kWh",
                    sign: -1,
                    moreInfo: charge.count == 1
                )
            }
            if let discharged {
                self.total(
                    .batteryOut,
                    label: .phrased(.namedBatteryDischarged, name: .phrase(.battery)),
                    energy: discharged,
                    cost: nil,
                    unit: "kWh",
                    bullet: true
                )
            }
            if let charged {
                self.total(
                    .batteryIn,
                    label: .phrased(.namedBatteryCharged, name: .phrase(.battery)),
                    energy: charged,
                    cost: nil,
                    unit: "kWh",
                    bullet: true
                )
            }
            if !batteries.isEmpty {
                self.total(
                    .batteryOut,
                    label: .phrase(.batteryTotal),
                    energy: total,
                    cost: nil,
                    unit: "kWh",
                    bullet: onlyTotals
                )
            }
        }

        /// One import or export meter: its row, or its share of the combined row, and its part of
        /// the grid total. Export counts negative.
        // swiftlint:disable:next function_parameter_count
        mutating func gridMeter(
            _ meter: String,
            cost costStatistic: String?,
            index: Int,
            category: EnergySourcesTableCategory,
            label: EnergyLabel?,
            combine: Bool,
            into combined: inout (energy: Pair, cost: Pair)?,
            total: inout Pair
        ) {
            let data = extract(meter, cost: costStatistic)
            guard data.hasData || data.cost != 0 || data.compareCost != 0 else {
                return
            }
            let sign: Double = category == .gridReturn ? -1 : 1
            total.current += sign * data.energy
            total.compare += sign * data.compareEnergy
            if onlyTotals {
                return
            }
            if combine {
                combined = (
                    Pair(
                        current: (combined?.energy.current ?? 0) + sign * data.energy,
                        compare: (combined?.energy.compare ?? 0) + sign * data.compareEnergy
                    ),
                    Pair(
                        current: (combined?.cost.current ?? 0) + sign * data.cost,
                        compare: (combined?.cost.compare ?? 0) + sign * data.compareCost
                    )
                )
                return
            }
            row(category, index, meter, data, cost: true, label: label, unit: "kWh", sign: sign)
        }

        mutating func grid(_ sources: [EnergyGridSource], info: EnergyInfo) {
            let netCost = sources.isEmpty ? nil : changes.gridNetCost(sources, info: info)
            let compareNetCost = sources.isEmpty ? nil : compareChanges?.gridNetCost(sources, info: info)
            hasGridCost = netCost != nil || compareNetCost != nil
            gridCost = Pair(current: netCost ?? 0, compare: compareNetCost ?? 0)

            var total = Pair()
            var imported: (energy: Pair, cost: Pair)?
            var exported: (energy: Pair, cost: Pair)?
            var importIndex = 0
            var exportIndex = 0
            let combined = combines(sources.count)
            for source in sources {
                if let meter = source.importStatistic {
                    let label: EnergyLabel? = source.name.map {
                        source.exportStatistic != nil ? .phrased(.namedGridImported, name: .name($0)) : .name($0)
                    }
                    gridMeter(
                        meter,
                        cost: source.costStatistic ?? info.costSensors[meter],
                        index: importIndex,
                        category: .gridConsumption,
                        label: label,
                        combine: combined,
                        into: &imported,
                        total: &total
                    )
                    importIndex += 1
                }
                if let meter = source.exportStatistic {
                    let label: EnergyLabel? = source.name.map {
                        source.importStatistic != nil ? .phrased(.namedGridExported, name: .name($0)) : .name($0)
                    }
                    gridMeter(
                        meter,
                        cost: source.compensationStatistic ?? info.costSensors[meter],
                        index: exportIndex,
                        category: .gridReturn,
                        label: label,
                        combine: combined,
                        into: &exported,
                        total: &total
                    )
                    exportIndex += 1
                }
            }
            if let imported {
                let exports = sources.contains { $0.exportStatistic != nil }
                self.total(
                    .gridConsumption,
                    label: exports ? .phrased(.namedGridImported, name: .phrase(.grid)) : .phrase(.grid),
                    energy: imported.energy,
                    cost: imported.cost,
                    unit: "kWh",
                    bullet: true
                )
            }
            if let exported {
                let imports = sources.contains { $0.importStatistic != nil }
                self.total(
                    .gridReturn,
                    label: imports ? .phrased(.namedGridExported, name: .phrase(.grid)) : .phrase(.grid),
                    energy: exported.energy,
                    cost: exported.cost,
                    unit: "kWh",
                    bullet: true
                )
            }
            if sources.contains(where: { $0.importStatistic != nil || $0.exportStatistic != nil }) {
                self.total(
                    .gridConsumption,
                    label: .phrase(.gridTotal),
                    energy: total,
                    cost: hasGridCost ? gridCost : nil,
                    unit: "kWh",
                    bullet: onlyTotals
                )
            }
        }
    }
}
