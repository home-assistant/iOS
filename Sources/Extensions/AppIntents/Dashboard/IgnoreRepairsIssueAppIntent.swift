import AppIntents
import Foundation
import Shared

/// Ignores one of the issues the integrations raised, or stops ignoring it, as the repairs
/// page's Ignore and Unignore do. Hands back the server's reply as JSON.
struct IgnoreRepairsIssueAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Ignore repairs issue"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The integration that raised the issue.
    @Parameter(title: "Domain")
    var domain: String

    @Parameter(title: "Issue ID")
    var issueId: String

    @Parameter(title: "Ignore")
    var ignore: Bool

    init() {}

    init(serverId: String, domain: String, issueId: String, ignore: Bool) {
        self.serverId = serverId
        self.domain = domain
        self.issueId = issueId
        self.ignore = ignore
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(
            to: .ignoreRepairsIssue,
            on: server(),
            data: ["domain": domain, "issue_id": issueId, "ignore": ignore]
        ))
    }
}
