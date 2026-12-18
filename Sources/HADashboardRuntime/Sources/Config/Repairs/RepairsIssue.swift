import Foundation

/// An issue of the repairs list (`RepairsIssue` of `repairs/list_issues`).
public struct RepairsIssue: Identifiable, Equatable, Sendable {
    public var id: String {
        "\(domain).\(issueId)"
    }

    /// The integration that raised it.
    public let domain: String
    /// The integration it is about, when another one raised it: its icon stands for it.
    public let issueDomain: String?
    public let issueId: String
    /// Whether the integration has a flow to fix it.
    public let isFixable: Bool
    public let severity: RepairsIssueSeverity
    /// The version of Home Assistant it stops working in.
    public let breaksInVersion: String?
    public let isIgnored: Bool
    public let created: Date?
    /// The version it was ignored in.
    public let dismissedVersion: String?
    public let learnMoreURL: URL?
    public let translationKey: String?
    public let translationPlaceholders: [String: String]

    public init(
        domain: String,
        issueDomain: String? = nil,
        issueId: String,
        isFixable: Bool = false,
        severity: RepairsIssueSeverity = .warning,
        breaksInVersion: String? = nil,
        isIgnored: Bool = false,
        created: Date? = nil,
        dismissedVersion: String? = nil,
        learnMoreURL: URL? = nil,
        translationKey: String? = nil,
        translationPlaceholders: [String: String] = [:]
    ) {
        self.domain = domain
        self.issueDomain = issueDomain
        self.issueId = issueId
        self.isFixable = isFixable
        self.severity = severity
        self.breaksInVersion = breaksInVersion
        self.isIgnored = isIgnored
        self.created = created
        self.dismissedVersion = dismissedVersion
        self.learnMoreURL = learnMoreURL
        self.translationKey = translationKey
        self.translationPlaceholders = translationPlaceholders
    }

    /// Reads one entry of `repairs/list_issues`.
    public init?(value: HADashboardValue) {
        guard let domain = value["domain"]?.stringValue, let issueId = value["issue_id"]?.stringValue else {
            return nil
        }
        var placeholders: [String: String] = [:]
        for (key, placeholder) in value["translation_placeholders"]?.objectValue ?? [:] {
            placeholders[key] = placeholder.stringValue ?? placeholder.doubleValue.map { "\($0)" }
        }
        self.init(
            domain: domain,
            issueDomain: value["issue_domain"]?.stringValue,
            issueId: issueId,
            isFixable: value["is_fixable"]?.boolValue ?? false,
            severity: RepairsIssueSeverity(value: value["severity"]?.stringValue),
            breaksInVersion: value["breaks_in_ha_version"]?.stringValue,
            isIgnored: value["ignored"]?.boolValue ?? false,
            created: value["created"]?.stringValue.flatMap(Self.date),
            dismissedVersion: value["dismissed_version"]?.stringValue,
            learnMoreURL: value["learn_more_url"]?.stringValue.flatMap(Self.safeURL),
            translationKey: value["translation_key"]?.stringValue,
            translationPlaceholders: placeholders
        )
    }

    /// The server's ISO dates, with or without fractions of a second.
    private static func date(_ text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }

    /// `sanitizeLinkUrl`: a web link only.
    private static func safeURL(_ text: String) -> URL? {
        guard let url = URL(string: text), let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme) else {
            return nil
        }
        return url
    }
}
