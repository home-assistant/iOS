import Foundation

/// One tab of the energy dashboard as its strategy generates it: a sections view.
public struct EnergyDashboardView: Equatable, Sendable {
    public let path: EnergyViewPath
    /// The sections in order. Sections only drawn on small screens hold the cards the sidebar
    /// holds on wider ones.
    public let sections: [EnergyDashboardSection]
    /// The cards of the sidebar column, drawn only with two view columns or more (Electricity).
    public let sidebar: [EnergyCard]
    public let badges: [EnergyBadge]
    /// At most how many view columns it lays out in; `nil` is the sections view's default (4).
    public let maxColumns: Int?
    /// Whether sections back-fill gaps (`dense_section_placement`).
    public let isDense: Bool
    /// Whether the date selection sits in its footer (all but the Now view and the wizard).
    public let showsDateSelection: Bool
    /// Whether the date selection's menu offers "Combine sources": some kind the view draws is
    /// set up more than once. The collection then starts with sources apart.
    public let showsCombineSourcesToggle: Bool

    public init(
        path: EnergyViewPath,
        sections: [EnergyDashboardSection] = [],
        sidebar: [EnergyCard] = [],
        badges: [EnergyBadge] = [],
        maxColumns: Int? = nil,
        isDense: Bool = false,
        showsDateSelection: Bool = true,
        showsCombineSourcesToggle: Bool = false
    ) {
        self.path = path
        self.sections = sections
        self.sidebar = sidebar
        self.badges = badges
        self.maxColumns = maxColumns
        self.isDense = isDense
        self.showsDateSelection = showsDateSelection
        self.showsCombineSourcesToggle = showsCombineSourcesToggle
    }

    /// The cards in the order one column shows them: every section's, small-screen ones
    /// included, and none of the sidebar's.
    public var cardsInOneColumn: [EnergyCard] {
        sections.flatMap { $0.cards.map(\.card) }
    }

    /// The cards in the order a wider screen shows them: the sections that are always drawn, and
    /// the sidebar's after them.
    public var cardsWithSidebar: [EnergyCard] {
        sections.filter { !$0.onlyOnSmallScreens }.flatMap { $0.cards.map(\.card) } + sidebar
    }
}
