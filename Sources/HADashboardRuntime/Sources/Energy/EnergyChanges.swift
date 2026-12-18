import Foundation
import HADashboardKit

/// How much each statistic grew in each part of a stretch: the reply to
/// `recorder/statistics_during_period` asked for its `change`.
public struct EnergyChanges: Equatable, Sendable {
    /// One part of the stretch and how much a statistic grew in it.
    public struct Change: Equatable, Sendable {
        public let start: Date
        public let value: Double

        public init(start: Date, value: Double) {
            self.start = start
            self.value = value
        }
    }

    /// By statistic, in the order of their starts.
    public let byStatistic: [String: [Change]]

    public init(byStatistic: [String: [Change]]) {
        self.byStatistic = byStatistic
    }

    /// Reads the reply, whose starts are milliseconds since 1970.
    public init(value: HADashboardValue) {
        var byStatistic: [String: [Change]] = [:]
        for (statistic, rows) in value.objectValue ?? [:] {
            byStatistic[statistic] = (rows.arrayValue ?? []).compactMap { row in
                guard let start = row["start"]?.doubleValue, let change = row["change"]?.doubleValue else {
                    return nil
                }
                return Change(start: Date(timeIntervalSince1970: start / 1000), value: change)
            }
            .sorted { $0.start < $1.start }
        }
        self.init(byStatistic: byStatistic)
    }

    /// How much a set of statistics grew over the whole stretch.
    public func total(_ statistics: [String]) -> Double {
        statistics.reduce(0) { sum, statistic in
            sum + (byStatistic[statistic] ?? []).reduce(0) { $0 + $1.value }
        }
    }

    /// How much a set of statistics grew in each part of the stretch, by its start.
    public func byStart(_ statistics: [String]) -> [Date: Double] {
        var sums: [Date: Double] = [:]
        for statistic in statistics {
            for change in byStatistic[statistic] ?? [] {
                sums[change.start, default: 0] += change.value
            }
        }
        return sums
    }

    /// The starts of every part of the stretch that any statistic grew in, in order.
    public var starts: [Date] {
        Set(byStatistic.values.joined().map(\.start)).sorted()
    }
}
