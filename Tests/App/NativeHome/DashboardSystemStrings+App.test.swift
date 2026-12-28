import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words the system's settings pages say in the app's language, where they count something or
/// name what went wrong.
struct DashboardSystemStringsAppTests {
    private let strings = DashboardSystemStrings.app

    @Test func countsAgreeWithTheirNumber() {
        let counted: [(Int) -> String] = [
            strings.summaryRepairs,
            strings.summaryUpdates,
            strings.logsOccurrences,
            strings.voiceExposedEntities,
            strings.eventsListenerCount,
        ]
        for count in counted {
            #expect(count(1) != count(2))
            #expect(count(2).contains("2"))
        }
        #expect(strings.summaryRepairs(1) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigRepairsTitle,
            ["count": 1]
        ))
        #expect(
            strings.backupLastSuccessful("today", 1) == FrontendStrings
                .format(
                    FrontendStrings.uiPanelConfigBackupOverviewSummaryLastSuccessfulBackupDescription,
                    ["relative_time": "today", "count": 1]
                )
        )
        #expect(
            strings.backupLastSuccessful("today", 3) == FrontendStrings
                .format(
                    FrontendStrings.uiPanelConfigBackupOverviewSummaryLastSuccessfulBackupDescription,
                    ["relative_time": "today", "count": 3]
                )
        )
    }

    @Test func whatWentWrongIsNamed() {
        #expect(strings.backupFailedDescription("disk full").contains("disk full"))
        #expect(
            strings.logsMultipleMessages("a", 2) == FrontendStrings
                .format(FrontendStrings.uiPanelConfigLogsMultipleMessages, ["time": "a", "counter": 2])
        )
        #expect(strings.actionsFailed("light.turn_on").contains("light.turn_on"))
        #expect(strings.actionsMissingField("brightness").contains("brightness"))
        #expect(strings.actionsYAMLMissingField("brightness").contains("brightness"))
    }

    @Test func whatTheEventsPageLeavesOutIsCounted() {
        #expect(strings.eventsFilterIgnored(4) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsEventsFilterIgnored,
            ["count": 4]
        ))
        #expect(strings.eventsFilterIgnored(4).contains("4"))
        #expect(strings.eventsBufferDisclaimer(30).contains("30"))
    }
}
