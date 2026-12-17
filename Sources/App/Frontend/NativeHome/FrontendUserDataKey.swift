import Foundation

/// The keys the frontend saves what belongs to one user under.
enum FrontendUserDataKey: String, CaseIterable {
    /// The user's language and how they want numbers, dates and times written.
    case language
}
