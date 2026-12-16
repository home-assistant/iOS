import Foundation

/// The integrations of a server the native dashboards ask about before using them: asking a
/// server for what it does not run is an error in its log.
enum ServerComponent: String, CaseIterable {
    case energy
    case usagePrediction = "usage_prediction"
    /// What Assist needs.
    case conversation
}
