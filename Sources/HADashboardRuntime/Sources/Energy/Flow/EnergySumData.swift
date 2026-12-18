import Foundation

/// The electricity meters summed by what they measure, part by part and over the whole stretch:
/// the frontend's `getSummedData`.
///
/// A series is only there when a meter of it is set up, so `series[.toGrid] == nil` means no
/// export is measured, while an empty one means it is measured but did not grow.
public struct EnergySumData: Equatable, Sendable {
    /// Each series by the start of the part it grew in.
    public let series: [EnergySumSeries: [Date: Double]]
    /// Each series over the whole stretch.
    public let totals: [EnergySumSeries: Double]
    /// The start of every part any series grew in, in order.
    public let timestamps: [Date]

    public init(series: [EnergySumSeries: [Date: Double]], totals: [EnergySumSeries: Double], timestamps: [Date]) {
        self.series = series
        self.totals = totals
        self.timestamps = timestamps
    }

    public init(preferences: EnergyDashboardPreferences, changes: EnergyChanges) {
        var ids: [EnergySumSeries: [String]] = [:]
        for source in preferences.sources {
            switch source {
            case let .solar(solar):
                ids[.solar, default: []].append(solar.statistic)
            case let .home(home):
                ids[.home] = [home.statistic]
            case let .battery(battery):
                ids[.toBattery, default: []] += battery.chargeStatistics
                ids[.fromBattery, default: []] += battery.dischargeStatistics
            case let .grid(grid):
                if let meter = grid.importStatistic {
                    ids[.fromGrid, default: []].append(meter)
                }
                if let meter = grid.exportStatistic {
                    ids[.toGrid, default: []].append(meter)
                }
            case .gas, .water:
                break
            }
        }
        let batteries = preferences.batterySources
        if batteries.contains(where: \.isByDirection) {
            for flow in EnergyBatteryFlow.allCases {
                ids[EnergySumSeries(flow)] = batteries.compactMap { $0.flows?[flow] }
            }
            let totals = batteries.filter { !$0.isByDirection }
            ids[.toBatteryTotals] = totals.flatMap(\.chargeStatistics)
            ids[.fromBatteryTotals] = totals.flatMap(\.dischargeStatistics)
        }

        var series: [EnergySumSeries: [Date: Double]] = [:]
        var sums: [EnergySumSeries: Double] = [:]
        var timestamps: Set<Date> = []
        for (key, statistics) in ids {
            var values: [Date: Double] = [:]
            var sum = 0.0
            for statistic in statistics {
                for change in changes.byStatistic[statistic] ?? [] {
                    sum += change.value
                    values[change.start, default: 0] += change.value
                    timestamps.insert(change.start)
                }
            }
            series[key] = values
            sums[key] = sum
        }
        self.init(series: series, totals: sums, timestamps: timestamps.sorted())
    }

    /// The series' value in one part, `nil` when its meters are not set up.
    public func value(_ key: EnergySumSeries, at start: Date) -> Double? {
        series[key].map { $0[start] ?? 0 }
    }

    /// The series over the whole stretch, `nil` when its meters are not set up.
    public func total(_ key: EnergySumSeries) -> Double? {
        totals[key]
    }

    /// Whether any battery is set up by direction, so its directions are measured.
    public var hasMeasuredBatteryFlows: Bool {
        EnergyBatteryFlow.allCases.contains { series[EnergySumSeries($0)] != nil }
    }
}
