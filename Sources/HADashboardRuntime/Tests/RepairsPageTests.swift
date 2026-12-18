import Foundation
@testable import HADashboardRuntime
import Testing

/// What the repairs page lists, and what it calls each issue.
struct RepairsPageTests {
    private let reply: HADashboardValue = ["issues": [
        [
            "domain": "demo",
            "issue_id": "unfixable_problem",
            "severity": "warning",
            "ignored": false,
            "is_fixable": false,
            "created": "2026-12-17T09:25:00.123456+00:00",
            "learn_more_url": "https://www.home-assistant.io/",
            "translation_key": "unfixable_problem",
            "translation_placeholders": ["name": "Lamp"],
        ],
        [
            "domain": "homeassistant",
            "issue_id": "deprecated_yaml",
            "severity": "critical",
            "ignored": true,
            "dismissed_version": "2026.11.0",
            "is_fixable": true,
            "learn_more_url": "javascript:alert(1)",
        ],
        [
            "domain": "demo",
            "issue_id": "new_kind",
            "severity": "catastrophic",
        ],
    ]]

    private var page: RepairsPage {
        RepairsPage(issues: reply, translations: [
            "component.demo.issues.unfixable_problem.title": "{name} cannot be fixed",
            "component.demo.issues.unfixable_problem.description": "Replace **{name}**.",
        ])
    }

    @Test func theMostSevereComeFirstAndTheIgnoredOnlyWhenAskedFor() {
        #expect(page.issues(showingIgnored: true).map(\.issueId) == [
            "deprecated_yaml",
            "unfixable_problem",
            "new_kind",
        ])
        #expect(page.issues(showingIgnored: false).map(\.issueId) == ["unfixable_problem", "new_kind"])
    }

    @Test func anIssueIsReadAsTheServerSendsIt() throws {
        let issue = try #require(page.issues.first { $0.issueId == "deprecated_yaml" })

        #expect(issue.severity == .critical)
        #expect(issue.isIgnored)
        #expect(issue.isFixable)
        #expect(issue.dismissedVersion == "2026.11.0")
        // Only a web link is followed.
        #expect(issue.learnMoreURL == nil)
        #expect(page.issues.first { $0.issueId == "new_kind" }?.severity == .unknown)
        #expect(page.issues.first { $0.issueId == "unfixable_problem" }?.created != nil)
    }

    @Test func anIssueIsCalledWhatItsIntegrationCallsItWithItsPlaceholders() throws {
        let issue = try #require(page.issues.first { $0.issueId == "unfixable_problem" })
        let unnamed = try #require(page.issues.first { $0.issueId == "new_kind" })

        #expect(page.title(of: issue) == "Lamp cannot be fixed")
        #expect(page.description(of: issue) == "Replace **Lamp**.")
        #expect(page.shortTitle(of: issue) == nil)
        #expect(page.title(of: unnamed) == "demo: new_kind")
    }

    @Test func onlyCriticalIssuesAndErrorsSayHowSevereTheyAre() {
        #expect(RepairsIssueSeverity.allCases.filter(\.isSaid) == [.critical, .error])
        #expect(RepairsIssueSeverity.allCases.map(\.rawValue) == ["critical", "error", "warning", "unknown"])
    }
}
