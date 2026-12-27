import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// A home summary's figures in words, as `hui-home-summary-card` writes them.
struct DashboardHomeSummaryTextTests {
    @Test func lightsAreCountedOrAllOff() {
        #expect(DashboardHomeSummaryText.text(for: .lights(on: 3)) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountLightsOn,
            ["count": 3]
        ))
        #expect(DashboardHomeSummaryText.text(for: .lights(on: 0)) == FrontendStrings.uiCardHomeSummaryAllLightsOff)
    }

    @Test func aTemperatureRangeCollapsesWhenItsEndsMeet() {
        func number(_ value: Double) -> String {
            value.formatted(.number.precision(.fractionLength(1)))
        }
        #expect(
            DashboardHomeSummaryText.text(for: .temperatureRange(min: 19.04, max: 22.46))
                == "\(number(19.0)) - \(number(22.5))°"
        )
        #expect(DashboardHomeSummaryText.text(for: .temperatureRange(min: 21, max: 21.02)) == "\(number(21))°")
    }

    @Test func alertsAreOnlyMentionedWhenThereAreAny() {
        #expect(DashboardHomeSummaryText.text(for: .alerts(active: 0)) == nil)
        #expect(DashboardHomeSummaryText.text(for: .alerts(active: 1)) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountActiveAlerts,
            ["count": 1]
        ))
        #expect(DashboardHomeSummaryText.text(for: .alerts(active: 5)) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountActiveAlerts,
            ["count": 5]
        ))
    }

    @Test func securitySaysWhatIsOpen() {
        func text(_ warnings: Int, _ unlocked: Int, _ disarmed: Int, _ hasLocks: Bool) -> String? {
            DashboardHomeSummaryText.text(for: .security(
                warnings: warnings,
                unlockedLocks: unlocked,
                disarmedAlarms: disarmed,
                hasLocksOrAlarms: hasLocks
            ))
        }
        #expect(text(0, 0, 0, false) == nil)
        #expect(text(1, 0, 0, false) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountWarnings,
            ["count": 1]
        ))
        #expect(text(2, 0, 0, false) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountWarnings,
            ["count": 2]
        ))
        #expect(text(0, 2, 1, true) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountLocksUnlocked,
            ["count": 2]
        ))
        #expect(text(0, 0, 1, true) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountAlarmsDisarmed,
            ["count": 1]
        ))
        #expect(text(0, 0, 0, true) == FrontendStrings.uiCardHomeSummaryAllSecure)
        // A warning is not contradicted by "All secure".
        #expect(text(1, 0, 0, true) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountWarnings,
            ["count": 1]
        ))
        #expect(
            text(3, 1, 0, true) ==
                "\(FrontendStrings.format(FrontendStrings.uiCardHomeSummaryCountWarnings, ["count": 3])), \(FrontendStrings.format(FrontendStrings.uiCardHomeSummaryCountLocksUnlocked, ["count": 1]))"
        )
    }

    @Test func mediaPlayersAreCountedOrNonePlaying() {
        #expect(DashboardHomeSummaryText.text(for: .mediaPlayers(playing: 2)) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountMediaPlaying,
            ["count": 2]
        ))
        #expect(
            DashboardHomeSummaryText.text(for: .mediaPlayers(playing: 0)) == FrontendStrings
                .uiCardHomeSummaryNoMediaPlaying
        )
    }

    @Test func maintenanceListsEveryIssueOrAllGood() {
        #expect(
            DashboardHomeSummaryText.text(for: .maintenance(lowBatteries: 0, problems: 0, unavailable: 0))
                == FrontendStrings.uiCardHomeSummaryAllMaintenanceGood
        )
        #expect(DashboardHomeSummaryText.text(for: .maintenance(lowBatteries: 1, problems: 1, unavailable: 1)) == [
            FrontendStrings.format(FrontendStrings.uiCardHomeSummaryCountMaintenanceLowBatteryIssues, ["count": 1]),
            FrontendStrings.format(FrontendStrings.uiCardHomeSummaryCountMaintenanceProblemIssues, ["count": 1]),
            FrontendStrings.format(
                FrontendStrings.uiCardHomeSummaryCountMaintenanceIssuesUnavailableBatteryEntities,
                ["count": 1]
            ),
        ].joined(separator: ", "))
        #expect(DashboardHomeSummaryText.text(for: .maintenance(lowBatteries: 2, problems: 3, unavailable: 4)) == [
            FrontendStrings.format(FrontendStrings.uiCardHomeSummaryCountMaintenanceLowBatteryIssues, ["count": 2]),
            FrontendStrings.format(FrontendStrings.uiCardHomeSummaryCountMaintenanceProblemIssues, ["count": 3]),
            FrontendStrings.format(
                FrontendStrings.uiCardHomeSummaryCountMaintenanceIssuesUnavailableBatteryEntities,
                ["count": 4]
            ),
        ].joined(separator: ", "))
    }

    @Test func peopleAtHomeAreCountedOrNobody() {
        #expect(DashboardHomeSummaryText.text(for: .persons(home: 0)) == FrontendStrings.uiCardHomeSummaryNobodyHome)
        #expect(DashboardHomeSummaryText.text(for: .persons(home: 1)) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountPersonsHome,
            ["count": 1]
        ))
        #expect(DashboardHomeSummaryText.text(for: .persons(home: 4)) == FrontendStrings.format(
            FrontendStrings.uiCardHomeSummaryCountPersonsHome,
            ["count": 4]
        ))
    }

    @Test func nothingToSayIsNoText() {
        #expect(DashboardHomeSummaryText.text(for: .none) == nil)
    }
}
