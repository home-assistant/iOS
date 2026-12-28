import Foundation
import Shared

/// Puts a home summary's figures into words: the strings of `hui-home-summary-card`.
enum DashboardHomeSummaryText {
    /// - Returns: `nil` when the summary has nothing to say, which leaves the tile with its name
    ///   alone.
    static func text(for status: HomeSummaryStatus) -> String? {
        switch status {
        case let .lights(on):
            return on > 0 ? FrontendStrings
                .format(FrontendStrings.uiCardHomeSummaryCountLightsOn, ["count": on]) : FrontendStrings
                .uiCardHomeSummaryAllLightsOff
        case let .temperatureRange(lowest, highest):
            let low = lowest.formatted(.number.precision(.fractionLength(1)))
            let high = highest.formatted(.number.precision(.fractionLength(1)))
            return low == high ? "\(low)°" : "\(low) - \(high)°"
        case let .alerts(active):
            guard active > 0 else {
                return nil
            }
            return FrontendStrings.format(FrontendStrings.uiCardHomeSummaryCountActiveAlerts, ["count": active])
        case let .security(warnings, unlockedLocks, disarmedAlarms, hasLocksOrAlarms):
            let warningText: String? = warnings == 0 ? nil : FrontendStrings.format(
                FrontendStrings.uiCardHomeSummaryCountWarnings,
                ["count": warnings]
            )
            guard hasLocksOrAlarms else {
                return warningText
            }
            let statusText: String?
            if unlockedLocks > 0 {
                statusText = FrontendStrings.format(
                    FrontendStrings.uiCardHomeSummaryCountLocksUnlocked,
                    ["count": unlockedLocks]
                )
            } else if disarmedAlarms > 0 {
                statusText = FrontendStrings.format(
                    FrontendStrings.uiCardHomeSummaryCountAlarmsDisarmed,
                    ["count": disarmedAlarms]
                )
            } else {
                // With a warning to report, "All secure" would contradict it.
                statusText = warningText == nil ? FrontendStrings.uiCardHomeSummaryAllSecure : nil
            }
            return [warningText, statusText].compactMap { $0 }.joined(separator: ", ")
        case let .mediaPlayers(playing):
            return playing > 0 ? FrontendStrings.format(
                FrontendStrings.uiCardHomeSummaryCountMediaPlaying,
                ["count": playing]
            ) : FrontendStrings.uiCardHomeSummaryNoMediaPlaying
        case let .maintenance(lowBatteries, problems, unavailable):
            let parts: [String?] = [
                lowBatteries == 0 ? nil : FrontendStrings.format(
                    FrontendStrings.uiCardHomeSummaryCountMaintenanceLowBatteryIssues,
                    ["count": lowBatteries]
                ),
                problems == 0 ? nil : FrontendStrings.format(
                    FrontendStrings.uiCardHomeSummaryCountMaintenanceProblemIssues,
                    ["count": problems]
                ),
                unavailable == 0 ? nil : FrontendStrings.format(
                    FrontendStrings.uiCardHomeSummaryCountMaintenanceIssuesUnavailableBatteryEntities,
                    ["count": unavailable]
                ),
            ]
            let issues = parts.compactMap { $0 }
            return issues.isEmpty ? FrontendStrings.uiCardHomeSummaryAllMaintenanceGood : issues.joined(separator: ", ")
        case let .persons(home):
            guard home > 0 else {
                return FrontendStrings.uiCardHomeSummaryNobodyHome
            }
            return FrontendStrings.format(FrontendStrings.uiCardHomeSummaryCountPersonsHome, ["count": home])
        case .none:
            return nil
        }
    }
}
