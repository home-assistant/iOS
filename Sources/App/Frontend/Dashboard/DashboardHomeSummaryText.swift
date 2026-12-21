import Foundation
import Shared

/// Puts a home summary's figures into words: the strings of `hui-home-summary-card`.
enum DashboardHomeSummaryText {
    /// - Returns: `nil` when the summary has nothing to say, which leaves the tile with its name
    ///   alone.
    static func text(for status: HomeSummaryStatus) -> String? {
        typealias Strings = L10n.NativeHome.Status
        switch status {
        case let .lights(on):
            return on > 0 ? Strings.Lights.countOn(on) : Strings.Lights.allOff
        case let .temperatureRange(lowest, highest):
            let low = lowest.formatted(.number.precision(.fractionLength(1)))
            let high = highest.formatted(.number.precision(.fractionLength(1)))
            return low == high ? "\(low)°" : "\(low) - \(high)°"
        case let .alerts(active):
            guard active > 0 else {
                return nil
            }
            return active == 1 ? Strings.Alerts.CountActive.one(active) : Strings.Alerts.CountActive.other(active)
        case let .security(warnings, unlockedLocks, disarmedAlarms, hasLocksOrAlarms):
            let warningText: String? = warnings == 0 ? nil : warnings == 1
                ? Strings.Security.CountWarnings.one(warnings)
                : Strings.Security.CountWarnings.other(warnings)
            guard hasLocksOrAlarms else {
                return warningText
            }
            let statusText: String?
            if unlockedLocks > 0 {
                statusText = Strings.Security.countUnlocked(unlockedLocks)
            } else if disarmedAlarms > 0 {
                statusText = Strings.Security.countDisarmed(disarmedAlarms)
            } else {
                // With a warning to report, "All secure" would contradict it.
                statusText = warningText == nil ? Strings.Security.allSecure : nil
            }
            return [warningText, statusText].compactMap { $0 }.joined(separator: ", ")
        case let .mediaPlayers(playing):
            return playing > 0 ? Strings.Media.countPlaying(playing) : Strings.Media.nonePlaying
        case let .maintenance(lowBatteries, problems, unavailable):
            let parts: [String?] = [
                lowBatteries == 0 ? nil : lowBatteries == 1
                    ? Strings.Maintenance.LowBattery.one(lowBatteries)
                    : Strings.Maintenance.LowBattery.other(lowBatteries),
                problems == 0 ? nil : problems == 1
                    ? Strings.Maintenance.Problem.one(problems)
                    : Strings.Maintenance.Problem.other(problems),
                unavailable == 0 ? nil : unavailable == 1
                    ? Strings.Maintenance.Unavailable.one(unavailable)
                    : Strings.Maintenance.Unavailable.other(unavailable),
            ]
            let issues = parts.compactMap { $0 }
            return issues.isEmpty ? Strings.Maintenance.allGood : issues.joined(separator: ", ")
        case let .persons(home):
            guard home > 0 else {
                return Strings.Persons.nobodyHome
            }
            return home == 1 ? Strings.Persons.CountHome.one(home) : Strings.Persons.CountHome.other(home)
        case .none:
            return nil
        }
    }
}
