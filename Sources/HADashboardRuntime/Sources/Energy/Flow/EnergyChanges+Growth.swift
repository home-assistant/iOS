import Foundation

public extension EnergyChanges {
    /// How much one statistic grew over the stretch, `nil` when it has no changes at all: the
    /// frontend's `calculateStatisticSumGrowth`.
    func growth(_ statistic: String) -> Double? {
        guard let changes = byStatistic[statistic], !changes.isEmpty else {
            return nil
        }
        return changes.reduce(0) { $0 + $1.value }
    }

    /// How much a set of statistics grew, `nil` when none has any changes.
    func growth(_ statistics: [String]) -> Double? {
        statistics.reduce(nil as Double?) { sum, statistic in
            growth(statistic).map { (sum ?? 0) + $0 } ?? sum
        }
    }

    /// The changes of several statistics added up per start, as if they were one meter: the
    /// frontend's `sumEnergyStatistics`. A repeated start within one statistic counts once.
    func summed(_ statistics: [String]) -> [Date: Double] {
        var sums: [Date: Double] = [:]
        for statistic in statistics {
            var previous: Date?
            for change in byStatistic[statistic] ?? [] where change.start != previous {
                previous = change.start
                sums[change.start, default: 0] += change.value
            }
        }
        return sums
    }

    /// The import cost of the grid less what its export earned, `nil` without any cost data: the
    /// frontend's `calculateGridNetCost`. A meter's cost is its own cost statistic, else the one
    /// the server keeps for it.
    func gridNetCost(_ sources: [EnergyGridSource], info: EnergyInfo) -> Double? {
        var total: Double?
        func add(_ meter: String?, _ costStatistic: String?, sign: Double) {
            guard let meter, let statistic = costStatistic ?? info.costSensors[meter] else {
                return
            }
            let cost = growth(statistic)
            if growth(meter) == nil, cost == nil || cost == 0 {
                return
            }
            total = (total ?? 0) + sign * (cost ?? 0)
        }
        for source in sources {
            add(source.importStatistic, source.costStatistic, sign: 1)
            add(source.exportStatistic, source.compensationStatistic, sign: -1)
        }
        return total
    }
}
