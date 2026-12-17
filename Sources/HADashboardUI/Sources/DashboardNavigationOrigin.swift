import Foundation

/// What was tapped to go somewhere, for whoever shows the dashboard to decide how the place is
/// shown.
public enum DashboardNavigationOrigin: String, CaseIterable, Sendable {
    /// A card, a badge, a row: anything that is not a heading.
    case card
    /// A section's heading, which shows a chevron: what it leads to is pushed over the screen
    /// it is on.
    case heading
}
