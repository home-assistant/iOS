import Foundation

/// The keys the frontend saves what belongs to one user under.
public enum FrontendUserDataKey: String, CaseIterable, Sendable {
    /// The user's language and how they want numbers, dates and times written.
    case language
    /// The theme the user chose, light or dark, and their colours for the frontend's own.
    case theme
    /// The dashboard the frontend opens on, and whether its pickers show entity ids.
    case core
}
