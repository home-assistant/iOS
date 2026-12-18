import Foundation

/// How bad an issue is, which orders the repairs list (`severitySort`).
public enum RepairsIssueSeverity: String, CaseIterable, Sendable {
    case critical
    case error
    case warning
    /// One the server added after this was written: listed last.
    case unknown

    /// Its place in the list: critical first.
    public var order: Int {
        switch self {
        case .critical: 1
        case .error: 2
        case .warning: 3
        case .unknown: 4
        }
    }

    /// Whether the list says it beside the issue: only critical issues and errors.
    public var isSaid: Bool {
        self == .critical || self == .error
    }

    public init(value: String?) {
        self = value.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
