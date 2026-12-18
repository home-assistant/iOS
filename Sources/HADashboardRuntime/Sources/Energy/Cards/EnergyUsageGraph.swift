import Foundation

/// The usage graph ("Electricity") as data: the frontend's `hui-energy-usage-graph-card`.
///
/// One series per meter (export and charge below the axis), the solar the home used, and, with a
/// home meter, what it measured beyond the sources. Where some battery discharge did not reach the
/// home, or some grid import charged a battery, a part with one source shows only what the home
/// used, and a part with several moves to a combined "Battery" or "Grid" series, so the bars above
/// the axis always add up to the home's use.
public struct EnergyUsageGraph: Equatable, Sendable {
    /// From the bottom of the stack up.
    public let series: [EnergyUsageSeries]
    /// The compared stretch's series, faded and stacked apart, on the main stretch's starts.
    public let compareSeries: [EnergyUsageSeries]
    /// The header chip: what the home used, `nil` when it is not more than 0.
    public let totalConsumption: Double?
    /// The header chip: the grid's import cost less export compensation, `nil` without costs.
    public let netCost: Double?

    /// - Parameter combine: Puts the grids and the batteries, where there are several, into one
    ///   series each: the card's own setting, else the collection's, else off.
    public init(
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges,
        compareChanges: EnergyChanges? = nil,
        info: EnergyInfo = EnergyInfo(),
        combine: Bool = false
    ) {
        let layout = Layout(preferences, combine: combine)
        let sum = EnergySumData(preferences: preferences, changes: changes)
        let consumption = EnergyConsumption(sum)
        self.series = layout.series(changes, sum: sum, consumption: consumption)
        if let compareChanges {
            let compareSum = EnergySumData(preferences: preferences, changes: compareChanges)
            self.compareSeries = layout.series(
                compareChanges,
                sum: compareSum,
                consumption: EnergyConsumption(compareSum)
            )
        } else {
            self.compareSeries = []
        }
        self.totalConsumption = consumption.total.usedTotal > 0 ? consumption.total.usedTotal : nil
        self.netCost = changes.gridNetCost(preferences.gridSources, info: info)
    }

    /// The legend: one item per series that has bars in either stretch, in stack order.
    public var legend: [EnergyUsageSeries] {
        let compareWithData = Set(compareSeries.filter { !$0.points.isEmpty }.map(\.id))
        return series.filter { !$0.points.isEmpty || compareWithData.contains($0.id) }
    }

    /// In parts where some of the sources' energy did not reach the home, which source the home
    /// used is ambiguous when several had some: the frontend's `buildCombinedUsed`. A part with
    /// one source (ignoring those under 1% of the part) shows what the home used on that source's
    /// bar; one with several moves to the combined series this returns, `nil` when it has none.
    static func combinedUsed(
        _ bySource: inout [String: [Date: Double]],
        notUsed: [Date: Double],
        used: [Date: Double]
    ) -> [Date: Double]? {
        var combined: [Date: Double] = [:]
        for (start, notUsedInPart) in notUsed where notUsedInPart.frontendRounded(3) != 0 {
            let total = bySource.values.reduce(0) { $0 + ($1[start] ?? 0) }
            let sources = bySource.keys.filter { (bySource[$0]?[start] ?? -.infinity) > total * 0.01 }
            for key in bySource.keys {
                bySource[key]?[start] = nil
            }
            if sources.count == 1 {
                bySource[sources[0]]?[start] = used[start]
            } else if (used[start] ?? 0).frontendRounded(3) != 0 {
                combined[start] = used[start]
            }
        }
        return combined.isEmpty ? nil : combined
    }
}

extension EnergyUsageGraph {
    /// What the series are, worked out once from the preferences.
    private struct Layout {
        /// The per-source kinds in the order their first source appears.
        var kinds: [EnergyUsageSeriesKind] = []
        var statistics: [EnergyUsageSeriesKind: [String]] = [:]
        var labels: [EnergyUsageSeriesKind: [String: EnergyLabel]] = [:]
        var hasSolar = false
        /// Batteries set up by direction draw the sum of their charge directions, and only what
        /// reached the home of their discharge, by their key statistic.
        var directionSeries: [EnergyUsageSeriesKind: [String: [String]]] = [:]
        /// Every statistic of a battery kind, for combined sources.
        var combinedBattery: [EnergyUsageSeriesKind: [String]] = [.toBattery: [], .fromBattery: []]
        var combinedKinds: Set<EnergyUsageSeriesKind> = []
        var homeLabel: EnergyLabel = .locationName

        init(_ preferences: EnergyDashboardPreferences, combine: Bool) {
            for source in preferences.sources {
                switch source {
                case .solar:
                    self.hasSolar = true
                case let .battery(battery):
                    add(battery)
                case let .grid(grid):
                    add(grid)
                case .gas, .water, .home:
                    break
                }
            }
            if combine, preferences.gridSources.count > 1 {
                combinedKinds.formUnion([.fromGrid, .toGrid])
            }
            if combine, preferences.batterySources.count > 1 {
                combinedKinds.formUnion([.toBattery, .fromBattery])
            }
            let grid = EnergyLabel.phrase(.grid)
            let battery = EnergyLabel.phrase(.battery)
            let combinedLabels: [EnergyUsageSeriesKind: EnergyLabel] = [
                .fromGrid: statistics[.toGrid] != nil ? .phrased(.namedGridConsumed, name: grid) : grid,
                .toGrid: statistics[.fromGrid] != nil ? .phrased(.namedGridExported, name: grid) : grid,
                .toBattery: .phrased(.namedBatteryCharged, name: battery),
                .fromBattery: .phrased(.namedBatteryDischarged, name: battery),
            ]
            for kind in combinedKinds {
                if let first = statistics[kind]?.first, let label = combinedLabels[kind] {
                    labels[kind, default: [:]][first] = label
                }
            }
            if let home = preferences.homeSources.first?.name {
                self.homeLabel = .name(home)
            }
        }

        private mutating func add(_ kind: EnergyUsageSeriesKind, _ statistic: String) {
            if statistics[kind] == nil {
                kinds.append(kind)
            }
            statistics[kind, default: []].append(statistic)
        }

        private mutating func add(_ battery: EnergyBatterySource) {
            let charge = battery.chargeStatistics
            let discharge = battery.dischargeStatistics
            let chargeKey = charge.first ?? ""
            let dischargeKey = discharge.first ?? ""
            add(.toBattery, chargeKey)
            add(.fromBattery, dischargeKey)
            combinedBattery[.toBattery, default: []] += charge
            combinedBattery[.fromBattery, default: []] += discharge
            if let flows = battery.flows {
                directionSeries[.toBattery, default: [:]][chargeKey] = charge
                directionSeries[.fromBattery, default: [:]][dischargeKey] = [flows.batteryToHome].compactMap { $0 }
            }
            if let name = battery.label {
                labels[.toBattery, default: [:]][chargeKey] = .phrased(.namedBatteryCharged, name: name)
                labels[.fromBattery, default: [:]][dischargeKey] = .phrased(.namedBatteryDischarged, name: name)
            }
        }

        private mutating func add(_ grid: EnergyGridSource) {
            if let meter = grid.importStatistic {
                add(.fromGrid, meter)
                if let name = grid.name {
                    labels[.fromGrid, default: [:]][meter] = grid.exportStatistic != nil
                        ? .phrased(.namedGridConsumed, name: .name(name)) : .name(name)
                }
            }
            if let meter = grid.exportStatistic {
                add(.toGrid, meter)
                if let name = grid.name {
                    labels[.toGrid, default: [:]][meter] = grid.importStatistic != nil
                        ? .phrased(.namedGridExported, name: .name(name)) : .name(name)
                }
            }
        }

        /// A kind's values by source. Combined, the first source carries the sum and the others
        /// stay empty, so switching keeps the stack's order.
        private func sets(_ kind: EnergyUsageSeriesKind, _ changes: EnergyChanges) -> [String: [Date: Double]] {
            let ids = statistics[kind] ?? []
            var sets: [String: [Date: Double]] = [:]
            if combinedKinds.contains(kind) {
                for id in ids {
                    sets[id] = [:]
                }
                if let first = ids.first {
                    sets[first] = changes.summed(combinedBattery[kind] ?? ids)
                }
                return sets
            }
            for id in ids {
                if let summed = directionSeries[kind]?[id] {
                    sets[id] = changes.summed(summed)
                } else {
                    var set: [Date: Double] = [:]
                    for change in changes.byStatistic[id] ?? [] where set[change.start] == nil {
                        set[change.start] = change.value
                    }
                    sets[id] = set
                }
            }
            return sets
        }

        /// Puts what the home used of the batteries on their bars, returning the combined
        /// "Battery" series.
        private func usedBattery(
            _ bySource: inout [String: [Date: Double]],
            sum: EnergySumData,
            consumption: EnergyConsumption
        ) -> [Date: Double]? {
            var notUsed: [Date: Double] = [:]
            var used: [Date: Double] = [:]
            for start in sum.timestamps {
                used[start] = consumption[start].usedBattery
            }
            guard let measuredToHome = sum.series[.batteryToHome], !combinedKinds.contains(.fromBattery) else {
                for start in sum.timestamps {
                    notUsed[start] = (sum.series[.fromBattery]?[start] ?? 0) - consumption[start].usedBattery
                }
                return EnergyUsageGraph.combinedUsed(&bySource, notUsed: notUsed, used: used)
            }
            // Batteries set up by direction have their own bars; only the rest is estimated.
            let measured = Set(directionSeries[.fromBattery]?.keys.map { $0 } ?? [])
            var estimated = bySource.filter { !measured.contains($0.key) }
            for start in sum.timestamps {
                let usedInPart = consumption[start].usedBattery - max(measuredToHome[start] ?? 0, 0)
                used[start] = usedInPart
                notUsed[start] = (sum.series[.fromBatteryTotals]?[start] ?? 0) - usedInPart
            }
            let combined = EnergyUsageGraph.combinedUsed(&estimated, notUsed: notUsed, used: used)
            bySource.merge(estimated) { _, new in new }
            return combined
        }

        /// Puts what the home used of the grid on its bars where some import charged a battery,
        /// returning the combined "Grid" series.
        private func usedGrid(
            _ bySource: inout [String: [Date: Double]],
            sum: EnergySumData,
            consumption: EnergyConsumption
        ) -> [Date: Double]? {
            var notUsed: [Date: Double] = [:]
            var used: [Date: Double] = [:]
            for start in sum.timestamps {
                let flows = consumption[start]
                used[start] = flows.usedGrid
                // Measured flows can leave grid import that no estimate covers.
                notUsed[start] = sum.series[.batteryToHome] != nil
                    ? (sum.series[.fromGrid]?[start] ?? 0) - flows.usedGrid : flows.gridToBattery
            }
            return EnergyUsageGraph.combinedUsed(&bySource, notUsed: notUsed, used: used)
        }

        func series(_ changes: EnergyChanges, sum: EnergySumData, consumption: EnergyConsumption)
            -> [EnergyUsageSeries] {
            var order: [(kind: EnergyUsageSeriesKind, ids: [String])] = []
            var values: [EnergyUsageSeriesKind: [String: [Date: Double]]] = [:]
            for kind in kinds {
                order.append((kind, statistics[kind] ?? []))
                values[kind] = sets(kind, changes)
            }
            let timestamps = sum.timestamps
            if hasSolar {
                order.append((.usedSolar, ["used_solar"]))
                values[.usedSolar] = ["used_solar": Dictionary(uniqueKeysWithValues: timestamps.map {
                    ($0, consumption[$0].usedSolar)
                })]
            }
            if var bySource = values[.fromBattery] {
                let combined = usedBattery(&bySource, sum: sum, consumption: consumption)
                values[.fromBattery] = bySource
                order.append((.usedBattery, ["used_battery"]))
                values[.usedBattery] = ["used_battery": combined ?? [:]]
            }
            if var bySource = values[.fromGrid], sum.series[.toBattery] != nil {
                let combined = usedGrid(&bySource, sum: sum, consumption: consumption)
                values[.fromGrid] = bySource
                order.append((.usedGrid, ["used_grid"]))
                values[.usedGrid] = ["used_grid": combined ?? [:]]
            }
            if sum.series[.home] != nil {
                order.append((.usedHome, ["used_home"]))
                values[.usedHome] = ["used_home": Dictionary(uniqueKeysWithValues: timestamps.map { start in
                    let flows = consumption[start]
                    return (start, max(0, flows.usedTotal - flows.usedGrid - flows.usedSolar - flows.usedBattery))
                })]
            }

            let built: [EnergyUsageSeries] = order.flatMap { kind, ids -> [EnergyUsageSeries] in
                ids.map { id in
                    let source = values[kind]?[id] ?? [:]
                    let points: [EnergyChartPoint] = source.isEmpty ? [] : timestamps.map { start in
                        let value = source[start] ?? 0
                        return EnergyChartPoint(start: start, value: kind.isNegative && value != 0 ? -value : value)
                    }
                    return EnergyUsageSeries(
                        id: "\(id)-\(kind.rawValue)",
                        kind: kind,
                        statistic: kind.isPerSource ? id : nil,
                        label: label(kind, id),
                        colorIndex: kind.isPerSource ? statistics[kind]?.firstIndex(of: id) : nil,
                        points: points
                    )
                }
            }
            let indexed: [(offset: Int, element: EnergyUsageSeries)] = Array(built.enumerated())
            return indexed.sorted { lhs, rhs in
                let left = lhs.element.kind.stackOrder
                let right = rhs.element.kind.stackOrder
                return left != right ? left < right : lhs.offset < rhs.offset
            }.map(\.element)
        }

        private func label(_ kind: EnergyUsageSeriesKind, _ id: String) -> EnergyLabel {
            switch kind {
            case .usedGrid: .phrase(.combinedFromGrid)
            case .usedSolar: .phrase(.consumedSolar)
            case .usedBattery: .phrase(.consumedBattery)
            case .usedHome: homeLabel
            case .toBattery, .toGrid, .fromBattery, .fromGrid: labels[kind]?[id] ?? .statistic(id)
            }
        }
    }
}

private extension EnergyUsageSeriesKind {
    var isPerSource: Bool {
        switch self {
        case .toBattery, .toGrid, .fromBattery, .fromGrid: true
        case .usedSolar, .usedBattery, .usedGrid, .usedHome: false
        }
    }
}
