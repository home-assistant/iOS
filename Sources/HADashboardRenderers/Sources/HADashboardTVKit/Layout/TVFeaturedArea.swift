#if os(tvOS)
/// The area the television is in, shown on the home under the summaries: what is at hand of the room it is
/// watched from, in two rows at most.
public struct TVFeaturedArea {
    /// The rows it takes at most, whatever there is in the area. The rest is on the area's own page.
    static let maximumRows = 2

    private let name: String
    private let icon: String?
    private let path: String
    private let view: HADashboardView

    /// - Parameters:
    ///   - path: where the area's page is, which its heading leads to.
    ///   - view: the area's page, which the tiles are taken from.
    public init(name: String, icon: String?, path: String, view: HADashboardView) {
        self.name = name
        self.icon = icon
        self.path = path
        self.view = view
    }

    /// The area's name over its tiles. None when there is nothing in it to show.
    func cards(in context: HADashboardConditionContext) -> [HADashboardCard] {
        let tiles = Self.tiles(of: view.sectionsOnTV(wide: context, oneColumn: context, showsCustomCards: false))
        guard !tiles.isEmpty else {
            return []
        }
        var heading: [String: HADashboardValue] = [
            "type": "heading",
            "heading": .string(name),
            "tap_action": ["action": "navigate", "navigation_path": .string(path)],
        ]
        heading["icon"] = icon.map { .string($0) }
        return [HADashboardParser.card(from: .object(heading))] + tiles
    }

    /// As many tiles as fit, from each kind of thing in turn so that a room full of lights shows more than
    /// lights, in the order they have on the page.
    static func tiles(of sections: [HADashboardSection]) -> [HADashboardCard] {
        let groups = sections.flatMap { groups(of: $0.cards) }
        var chosen: [(place: Int, card: HADashboardCard)] = []
        var place = 0
        let placed = groups.map { group in
            group.map { card -> (place: Int, card: HADashboardCard) in
                place += 1
                return (place, card)
            }
        }
        let longest = placed.map(\.count).max() ?? 0
        for turn in 0 ..< longest {
            for group in placed where turn < group.count {
                let more = (chosen + [group[turn]]).sorted { $0.place < $1.place }
                if rows(of: more.map(\.card)) <= maximumRows {
                    chosen = more
                }
            }
        }
        return chosen.map(\.card)
    }

    /// The tiles under each heading. Anything taller than a tile, or that may not be there, is left to the
    /// area's page.
    private static func groups(of cards: [HADashboardCard]) -> [[HADashboardCard]] {
        var groups: [[HADashboardCard]] = [[]]
        for card in cards where !card.isDisabled {
            if card.isHeading {
                groups.append([])
            } else if card.isOneRowTile, card.visibility.isEmpty {
                groups[groups.count - 1].append(card)
            }
        }
        return groups.filter { !$0.isEmpty }
    }

    private static func rows(of cards: [HADashboardCard]) -> Int {
        TVDashboardGrid.flow(spans: cards.map(\.tvColumns), columns: TVDashboardMetrics.columns).count
    }
}
#endif
