import Foundation

/// What the repairs page shows (`ha-config-repairs-dashboard`): the issues the integrations
/// raised, the most severe first, without the ignored ones unless asked for, and what their
/// integrations call them.
public struct RepairsPage: Equatable, Sendable {
    /// Every issue, the most severe first.
    public let issues: [RepairsIssue]
    /// The integrations' words for their issues, by their key.
    public let translations: [String: String]

    public init(issues: [RepairsIssue], translations: [String: String] = [:]) {
        // `severitySort`, keeping the server's order within a severity.
        self.issues = issues.enumerated()
            .sorted { ($0.element.severity.order, $0.offset) < ($1.element.severity.order, $1.offset) }
            .map(\.element)
        self.translations = translations
    }

    /// Reads `repairs/list_issues` and the `issues` translations.
    public init(issues value: HADashboardValue, translations: [String: String]) {
        self.init(
            issues: (value["issues"]?.arrayValue ?? []).compactMap(RepairsIssue.init(value:)),
            translations: translations
        )
    }

    /// The issues the list shows: the ignored ones only when asked for.
    public func issues(showingIgnored: Bool) -> [RepairsIssue] {
        showingIgnored ? issues : issues.filter { !$0.isIgnored }
    }

    // MARK: - What an issue is called

    /// What the integration calls the issue, or its domain and key when it says nothing.
    public func title(of issue: RepairsIssue) -> String {
        text("title", of: issue) ?? fallback(of: issue)
    }

    /// The short title the details are headed with, when the integration has one.
    public func shortTitle(of issue: RepairsIssue) -> String? {
        text("short_title", of: issue)
    }

    /// What the issue is and what to do about it, in Markdown.
    public func description(of issue: RepairsIssue) -> String {
        text("description", of: issue) ?? fallback(of: issue)
    }

    private func fallback(of issue: RepairsIssue) -> String {
        "\(issue.domain): \(issue.translationKey ?? issue.issueId)"
    }

    /// `component.<domain>.issues.<key>.<field>`, with the issue's placeholders put in.
    private func text(_ field: String, of issue: RepairsIssue) -> String? {
        let key = "component.\(issue.domain).issues.\(issue.translationKey ?? issue.issueId).\(field)"
        guard var text = translations[key], !text.isEmpty else {
            return nil
        }
        for (name, value) in issue.translationPlaceholders {
            text = text.replacingOccurrences(of: "{\(name)}", with: value)
        }
        return text
    }
}
