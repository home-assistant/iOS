import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words about the server's startup are the app's translations, the ones that count too.
struct DashboardStartupStringsAppTests {
    private let strings = DashboardStartupStrings.app

    @Test func theWordsThatTakeAValueAreTheApps() {
        #expect(strings.integrations(1, 3) == FrontendStrings.format(
            FrontendStrings.uiStartupProgressIntegrations,
            ["done": 1, "total": 3]
        ))
        #expect(strings.elapsed(12) == FrontendStrings.format(
            FrontendStrings.uiStartupProgressElapsed,
            ["seconds": 12]
        ))
        #expect(
            strings.seconds("4.2") == FrontendStrings
                .format(FrontendStrings.uiStartupProgressSeconds, ["seconds": "4.2"])
        )
        #expect(strings.started(30) == FrontendStrings.format(
            FrontendStrings.uiStartupProgressStarted,
            ["seconds": 30]
        ))
    }

    @Test func oneIssueAndSeveralAreCountedInTheirOwnWords() {
        #expect(strings.startedWithIssues(30, 1) == FrontendStrings.format(
            FrontendStrings.uiStartupProgressStartedWithIssues,
            ["seconds": 30, "count": 1]
        ))
        #expect(strings.startedWithIssues(30, 2) == FrontendStrings.format(
            FrontendStrings.uiStartupProgressStartedWithIssues,
            ["seconds": 30, "count": 2]
        ))
        #expect(strings.noticeStartedWithIssues(1) == FrontendStrings.format(
            FrontendStrings.uiNotificationToastStartedWithIssues,
            ["count": 1]
        ))
        #expect(strings.noticeStartedWithIssues(2) == FrontendStrings.format(
            FrontendStrings.uiNotificationToastStartedWithIssues,
            ["count": 2]
        ))
    }
}
