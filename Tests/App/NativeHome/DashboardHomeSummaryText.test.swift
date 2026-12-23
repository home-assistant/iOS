import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// A home summary's figures in words, as `hui-home-summary-card` writes them.
struct DashboardHomeSummaryTextTests {
    private typealias Strings = L10n.NativeHome.Status

    @Test func lightsAreCountedOrAllOff() {
        #expect(DashboardHomeSummaryText.text(for: .lights(on: 3)) == Strings.Lights.countOn(3))
        #expect(DashboardHomeSummaryText.text(for: .lights(on: 0)) == Strings.Lights.allOff)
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
        #expect(DashboardHomeSummaryText.text(for: .alerts(active: 1)) == Strings.Alerts.CountActive.one(1))
        #expect(DashboardHomeSummaryText.text(for: .alerts(active: 5)) == Strings.Alerts.CountActive.other(5))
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
        #expect(text(1, 0, 0, false) == Strings.Security.CountWarnings.one(1))
        #expect(text(2, 0, 0, false) == Strings.Security.CountWarnings.other(2))
        #expect(text(0, 2, 1, true) == Strings.Security.countUnlocked(2))
        #expect(text(0, 0, 1, true) == Strings.Security.countDisarmed(1))
        #expect(text(0, 0, 0, true) == Strings.Security.allSecure)
        // A warning is not contradicted by "All secure".
        #expect(text(1, 0, 0, true) == Strings.Security.CountWarnings.one(1))
        #expect(
            text(3, 1, 0, true) ==
                "\(Strings.Security.CountWarnings.other(3)), \(Strings.Security.countUnlocked(1))"
        )
    }

    @Test func mediaPlayersAreCountedOrNonePlaying() {
        #expect(DashboardHomeSummaryText.text(for: .mediaPlayers(playing: 2)) == Strings.Media.countPlaying(2))
        #expect(DashboardHomeSummaryText.text(for: .mediaPlayers(playing: 0)) == Strings.Media.nonePlaying)
    }

    @Test func maintenanceListsEveryIssueOrAllGood() {
        #expect(
            DashboardHomeSummaryText.text(for: .maintenance(lowBatteries: 0, problems: 0, unavailable: 0))
                == Strings.Maintenance.allGood
        )
        #expect(DashboardHomeSummaryText.text(for: .maintenance(lowBatteries: 1, problems: 1, unavailable: 1)) == [
            Strings.Maintenance.LowBattery.one(1),
            Strings.Maintenance.Problem.one(1),
            Strings.Maintenance.Unavailable.one(1),
        ].joined(separator: ", "))
        #expect(DashboardHomeSummaryText.text(for: .maintenance(lowBatteries: 2, problems: 3, unavailable: 4)) == [
            Strings.Maintenance.LowBattery.other(2),
            Strings.Maintenance.Problem.other(3),
            Strings.Maintenance.Unavailable.other(4),
        ].joined(separator: ", "))
    }

    @Test func peopleAtHomeAreCountedOrNobody() {
        #expect(DashboardHomeSummaryText.text(for: .persons(home: 0)) == Strings.Persons.nobodyHome)
        #expect(DashboardHomeSummaryText.text(for: .persons(home: 1)) == Strings.Persons.CountHome.one(1))
        #expect(DashboardHomeSummaryText.text(for: .persons(home: 4)) == Strings.Persons.CountHome.other(4))
    }

    @Test func nothingToSayIsNoText() {
        #expect(DashboardHomeSummaryText.text(for: .none) == nil)
    }
}
