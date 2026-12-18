import HADashboardStrategies

/// What a home summary card would say, in English, from the numbers `HomeSummaryCalculator` works
/// out. The app puts its own translations here.
enum SummaryStatusText {
    static func text(for status: HomeSummaryStatus) -> String? {
        switch status {
        case let .lights(on):
            return on == 0 ? "All off" : "\(on) on"
        case let .temperatureRange(min, max):
            let low = min.formatted(.number.precision(.fractionLength(0 ... 1)))
            let high = max.formatted(.number.precision(.fractionLength(0 ... 1)))
            return min == max ? "\(low)°" : "\(low)° to \(high)°"
        case let .alerts(active):
            return active == 0 ? "No active alerts" : "\(active) active"
        case let .security(warnings, unlockedLocks, disarmedAlarms, hasLocksOrAlarms):
            if warnings > 0 {
                return "\(warnings) warnings"
            }
            if unlockedLocks > 0 {
                return "\(unlockedLocks) unlocked"
            }
            if disarmedAlarms > 0 {
                return "\(disarmedAlarms) disarmed"
            }
            return hasLocksOrAlarms ? "Secure" : nil
        case let .mediaPlayers(playing):
            return playing == 0 ? "Nothing playing" : "\(playing) playing"
        case let .maintenance(lowBatteries, problems, unavailable):
            let parts = [
                lowBatteries > 0 ? "\(lowBatteries) low batteries" : nil,
                problems > 0 ? "\(problems) problems" : nil,
                unavailable > 0 ? "\(unavailable) unavailable" : nil,
            ].compactMap { $0 }
            return parts.isEmpty ? "All good" : parts.joined(separator: ", ")
        case let .persons(home):
            return "\(home) home"
        case .none:
            return nil
        }
    }
}
