import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words about the server's startup are the app's translations, the ones that count too.
struct DashboardStartupStringsAppTests {
    private typealias Startup = L10n.NativeHome.Startup
    private let strings = DashboardStartupStrings.app

    @Test func theWordsThatTakeAValueAreTheApps() {
        #expect(strings.integrations(1, 3) == Startup.integrations(1, 3))
        #expect(strings.elapsed(12) == Startup.elapsed(12))
        #expect(strings.seconds("4.2") == Startup.seconds("4.2"))
        #expect(strings.started(30) == Startup.started(30))
    }

    @Test func oneIssueAndSeveralAreCountedInTheirOwnWords() {
        #expect(strings.startedWithIssues(30, 1) == Startup.StartedWithIssues.one(30, 1))
        #expect(strings.startedWithIssues(30, 2) == Startup.StartedWithIssues.other(30, 2))
        #expect(strings.noticeStartedWithIssues(1) == Startup.NoticeStartedWithIssues.one(1))
        #expect(strings.noticeStartedWithIssues(2) == Startup.NoticeStartedWithIssues.other(2))
    }
}
