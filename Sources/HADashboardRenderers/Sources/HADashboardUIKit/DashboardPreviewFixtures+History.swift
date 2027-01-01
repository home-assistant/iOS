import Foundation
import HAKit

public extension DashboardPreviewFixtures {
    /// What an entity went through over the last hours, made up and the same every time: a
    /// number wanders around the state it has now, a quarter of an hour at a time, and anything
    /// else that can be switched goes between its state and the other one every few hours.
    ///
    /// For previews and snapshot tests, whose charts would otherwise be empty.
    static func stateHistory(of entity: HAEntity, hours: Int, until now: Date) -> [DashboardHistoryPoint] {
        let start = now.addingTimeInterval(-Double(max(hours, 1)) * 3600)
        let seed = Double(entity.entityId.unicodeScalars.reduce(0) { $0 + Int($1.value) } % 17)
        if let value = Double(entity.state) {
            let amplitude = max(abs(value) * 0.15, 1)
            let count = max(hours, 1) * 4
            return (0 ... count).map { index in
                let phase = Double(index) / 8 + seed
                let reading = value + amplitude * (sin(phase) * 0.7 + sin(phase * 2.3) * 0.3)
                return DashboardHistoryPoint(
                    date: start.addingTimeInterval(Double(index) * 900),
                    state: String(format: "%.1f", reading)
                )
            }
        }
        guard let other = otherState[entity.state] else {
            return [DashboardHistoryPoint(date: start, state: entity.state)]
        }
        let switches = max(hours / 3, 1)
        return (0 ... switches).map { index in
            DashboardHistoryPoint(
                date: start.addingTimeInterval(Double(index) * 3 * 3600 + seed * 300),
                // The state it has now is the one the last band ends in.
                state: (switches - index).isMultiple(of: 2) ? entity.state : other
            )
        }
    }

    /// The recorder's statistics of an entity that reads a number, made up and the same every
    /// time: its average wanders around the reading it has now, its lowest and highest a little
    /// either side, and what it counts grows by a tenth of its reading each period. Periods whose
    /// statistics would not be made yet, those that end after `now`, are left out.
    static func statistics(
        of entity: HAEntity,
        request: DashboardStatisticsRequest,
        until now: Date
    ) -> [DashboardStatisticsPoint] {
        guard let value = Double(entity.state) else {
            return []
        }
        let length: TimeInterval = switch request.period {
        case .fiveMinutes: 300
        case .day: 86400
        case .week: 7 * 86400
        case .month: 30 * 86400
        case .hour, .auto, .unknown: 3600
        }
        let seed = Double(entity.entityId.unicodeScalars.reduce(0) { $0 + Int($1.value) } % 17)
        let amplitude = max(abs(value) * 0.2, 1)
        // Periods start on whole multiples of their length, as the recorder's do.
        var start = (request.start.timeIntervalSince1970 / length).rounded(.up) * length
        var points: [DashboardStatisticsPoint] = []
        var sum = 0.0
        while start + length <= (request.end ?? now).timeIntervalSince1970 {
            let phase = Double(points.count) / 3 + seed
            let mean = value + amplitude * (sin(phase) * 0.7 + sin(phase * 2.3) * 0.3)
            let change = abs(mean) / 10
            sum += change
            points.append(DashboardStatisticsPoint(
                start: Date(timeIntervalSince1970: start),
                end: Date(timeIntervalSince1970: start + length),
                mean: mean,
                min: mean - amplitude * 0.3,
                max: mean + amplitude * 0.4,
                state: mean,
                sum: sum,
                change: change
            ))
            start += length
        }
        return points
    }

    /// One statistic's figures over the month before `now`, out of ``statistics(of:request:until:)``
    /// a day at a time: what a `statistic` card is answered.
    static func statistic(of entity: HAEntity, until now: Date) -> [String: Double] {
        let days = statistics(
            of: entity,
            request: DashboardStatisticsRequest(
                statisticIds: [entity.entityId],
                start: now.addingTimeInterval(-30 * 86400),
                period: .day,
                types: [.mean, .min, .max, .change]
            ),
            until: now
        )
        guard !days.isEmpty else {
            return [:]
        }
        var figures: [String: Double] = [
            "mean": days.compactMap(\.mean).reduce(0, +) / Double(days.count),
            "change": days.compactMap(\.change).reduce(0, +),
        ]
        figures["min"] = days.compactMap(\.min).min()
        figures["max"] = days.compactMap(\.max).max()
        return figures
    }

    /// The state a two-state entity changes to from the one it is in.
    private static let otherState = [
        "on": "off", "off": "on",
        "locked": "unlocked", "unlocked": "locked",
        "open": "closed", "closed": "open",
        "home": "not_home", "not_home": "home",
    ]
}
