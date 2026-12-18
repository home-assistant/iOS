import Foundation

/// The keys the frontend saves what belongs to one user under.
public enum FrontendUserDataKey: String, CaseIterable, Sendable {
    /// The user's language and how they want numbers, dates and times written.
    case language
}
