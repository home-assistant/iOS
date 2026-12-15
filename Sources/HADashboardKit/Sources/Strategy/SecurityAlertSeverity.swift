import Foundation

/// How serious an active security alert is: the frontend's `SecurityAlertSeverity`.
public enum SecurityAlertSeverity: String, Equatable, Sendable {
    /// Shown at the top of the home dashboard while active.
    case alert
    /// Counted in the security summary.
    case warning
    case unknown
}
