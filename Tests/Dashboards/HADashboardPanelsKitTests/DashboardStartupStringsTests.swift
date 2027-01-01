import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// The English said about a server's startup when the host hands in no translations, as the
/// frontend writes it.
struct DashboardStartupStringsTests {
    private let strings = DashboardPanelStrings().startup

    @Test func everyPlainStringSaysSomething() {
        let values = Mirror(reflecting: strings).children.compactMap { $0.value as? String }

        #expect(values.count == 15)
        #expect(values.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty })
    }

    @Test func everyPhaseHasItsWords() {
        #expect(BootstrapPhase.allCases.map(strings.phase) == [
            "Preparing startup",
            "Setting up integrations",
            "Finishing integration setup",
            "Running final startup tasks",
            "Home Assistant has started",
            // One this version does not know.
            "Home Assistant is starting",
        ])
    }

    @Test func theCountsAndTimesArePutIn() {
        #expect(strings.integrations(10, 40) == "10 of 40 integrations set up")
        #expect(strings.elapsed(12) == "Starting for 12 s")
        #expect(strings.seconds("8.5") == "8.5 s")
        #expect(strings.started(35) == "Home Assistant started in 35 s.")
    }

    @Test func theIntegrationsThatNeedAttentionAreCountedInTheSingularAndThePlural() {
        #expect(strings.startedWithIssues(35, 1) == "Home Assistant started in 35 s. 1 integration needs attention.")
        #expect(strings.startedWithIssues(35, 2) == "Home Assistant started in 35 s. 2 integrations need attention.")
        #expect(strings.noticeStartedWithIssues(1) == "Home Assistant has started. 1 integration needs attention.")
        #expect(strings.noticeStartedWithIssues(3) == "Home Assistant has started. 3 integrations need attention.")
    }

    @Test func aNoticeSaysWhatTheFrontendsToastDoes() {
        let starting = strings.notice(.starting)
        #expect(starting.message == "Home Assistant is starting")
        #expect(starting.supporting == "Some features may not be available yet")
        #expect(strings.detailsAction(of: .starting) == "Startup details")

        let started = strings.notice(.started(issues: 0))
        #expect(started.message == "Home Assistant has started!")
        #expect(started.supporting == nil)
        #expect(
            strings.notice(.started(issues: 2)).message
                == "Home Assistant has started. 2 integrations need attention."
        )
        #expect(strings.detailsAction(of: .started(issues: 2)) == "Details")
    }

    @Test func aHostsTranslationIsSaidInstead() {
        var strings = DashboardStartupStrings()
        strings.phaseSetup = "Integraties instellen"
        strings.startedWithIssues = { "Gestart in \($0) s, \($1) mislukt." }

        #expect(strings.phase(.setup) == "Integraties instellen")
        #expect(strings.startedWithIssues(35, 2) == "Gestart in 35 s, 2 mislukt.")
    }
}
