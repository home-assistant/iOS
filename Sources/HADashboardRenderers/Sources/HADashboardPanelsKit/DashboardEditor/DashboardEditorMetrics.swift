import Foundation

/// Sizes the parts of the dashboard editor share.
enum DashboardEditorMetrics {
    /// How much of itself what something is dragged over shows.
    static let targetedOpacity = 0.5
    /// How many of a section's columns the button that adds a card takes.
    static let addCardColumns = 6
    /// The corners of a badge's outline, half of its height.
    static let badgeCornerRadius: CGFloat = 18
    /// How far a badge's menu reaches outside it: a badge is small, and what it shows stays readable.
    static let badgeOverhang: CGFloat = 14
    /// The width from which a view with a sidebar has it beside the main column.
    static let twoColumnsWidth: CGFloat = 760
}
