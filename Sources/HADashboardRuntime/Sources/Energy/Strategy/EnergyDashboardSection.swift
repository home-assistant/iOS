import Foundation

/// A section of an energy view: a grid of cards spanning one or more view columns.
public struct EnergyDashboardSection: Equatable, Sendable {
    public let cards: [EnergyPlacedCard]
    /// How many view columns it spans.
    public let columnSpan: Int
    /// Whether it is only drawn with a single view column (a phone), because on wider screens
    /// the same cards sit in the sidebar.
    public let onlyOnSmallScreens: Bool

    public init(_ cards: [EnergyPlacedCard], columnSpan: Int = 1, onlyOnSmallScreens: Bool = false) {
        self.cards = cards
        self.columnSpan = columnSpan
        self.onlyOnSmallScreens = onlyOnSmallScreens
    }
}
