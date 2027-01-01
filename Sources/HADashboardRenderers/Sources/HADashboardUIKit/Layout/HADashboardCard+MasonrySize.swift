import Foundation

extension HADashboardCard {
    /// How tall the card counts as when a masonry view fills its columns, in the frontend's unit of
    /// about 50 points: each card's `getCardSize`.
    ///
    /// A card its conditions hide counts all the same, as it does in the frontend.
    ///
    /// - Parameter needsKeypad: Whether an alarm asks for a code of digits.
    func masonrySize(needsKeypad: (String) -> Bool) -> Double {
        switch content {
        case .heading, .error, .unknown:
            return 1
        case let .tile(tile):
            let features = Self.featureRows(
                count: tile.features.count,
                isInline: tile.featuresPosition == .inline && !tile.isVertical
            )
            return 1 + (tile.isVertical ? 1 : 0) + features
        case let .area(area):
            let picture: Double = area.displayType == .compact ? (area.isVertical ? 1 : 0) : 2
            let features = Self.featureRows(
                count: area.features.count,
                isInline: area.featuresPosition == .inline && !area.isVertical
            )
            return 1 + picture + features
        case let .homeSummary(card):
            return card.isVertical ? 2 : 1
        case let .shortcut(card):
            return card.isVertical ? 2 : 1
        case let .repairs(card), let .updates(card), let .discoveredDevices(card):
            return card.isVertical ? 2 : 1
        case let .toggleGroup(card):
            return card.isVertical == true ? 2 : 1
        case let .alert(card):
            return card.isVertical == true ? 2 : 1
        case let .markdown(card):
            if let size = card.cardSize {
                return Double(size)
            }
            let lines = card.content.components(separatedBy: "\n").count
            return (Double(lines) / 2).rounded() + (card.title == nil ? 0 : 1)
        case .emptyState, .starting:
            return 2
        case .recoveryMode, .pictureEntity, .pictureGlance, .mediaControl, .plantStatus, .distribution:
            return 3
        case .gauge, .pictureElements:
            return 4
        case .light, .picture:
            return 5
        case .thermostat, .humidifier:
            return 7
        case .calendar:
            return 12
        case let .conditional(conditional):
            return conditional.card.masonrySize(needsKeypad: needsKeypad)
        case let .entityFilter(filter):
            return EntityFilterRules.innerCard(filter.card, entities: []).masonrySize(needsKeypad: needsKeypad)
        case let .entities(card):
            let header = card.title != nil || EntitiesHeaderToggle.isShown(on: card)
            return (header ? 2 : 0)
                + Double(max(1, card.rows.count))
                + Self.size(of: card.header)
                + Self.size(of: card.footer)
        case let .verticalStack(stack):
            return stack.cards.reduce(0) { $0 + $1.masonrySize(needsKeypad: needsKeypad) }
        case let .horizontalStack(stack):
            return stack.cards.map { $0.masonrySize(needsKeypad: needsKeypad) }.max() ?? 0
        case let .grid(grid):
            return Self.gridSize(of: grid, needsKeypad: needsKeypad)
        case let .button(button):
            return (button.showsIcon ? 4 : 0) + (button.showsName ? 1 : 0)
        case .entity, .statistic:
            return Self.readingSize(hasFooter: raw["footer"] != nil)
        case let .sensor(sensor):
            // The frontend draws the graph as the card's footer.
            return Self.readingSize(hasFooter: sensor.showsGraph || raw["footer"] != nil)
        case let .glance(glance):
            let lines = [glance.showsIcon, glance.showsName, glance.showsState].filter { $0 }.count
            let rows = (Double(glance.entities.count) / Double(max(1, glance.columns ?? 5))).rounded(.up)
            return (glance.title == nil ? 0 : 2) + Double(lines) * rows
        case let .weatherForecast(card):
            return 1
                + (card.showsCurrent ? 1 : 0)
                + (card.showsForecast ? 1 : 0)
                + (card.forecastType == "daily" ? 1 : 0)
        case let .clock(clock):
            return clock.size == .small ? 1 : 2
        case let .date(date):
            return date.dateSize == .medium || date.dateSize == .large ? 2 : 1
        case let .logbook(card):
            return 9 + (card.title == nil ? 0 : 1)
        case let .alarmPanel(card):
            return needsKeypad(card.entity) ? 10 : 4
        case let .historyGraph(card):
            return card.title == nil ? 2 * Double(max(1, card.entities.count)) : 2
        case let .statisticsGraph(card):
            return 5 + (card.title == nil ? 0 : 2) + (card.hidesLegend == true ? 0 : Double(card.entities.count))
        case let .timerList(card):
            return 3 + (card.title == nil ? 0 : 1)
        case let .todoList(card):
            return 3 + (card.title == nil ? 0 : 2)
        case let .map(card):
            guard let ratio = card.aspectRatio else { return 7 }
            let rows = (Self.heightPercentage(of: ratio, fallback: 100) / 25).rounded(.down)
            return 1 + rows
        case let .iframe(card):
            return 1 + Self.heightPercentage(of: card.aspectRatio, fallback: 50) / 25
        case let .energy(card):
            return Self.size(of: card.kind)
        }
    }

    private static let headerFooterSize = 3.0

    private static func readingSize(hasFooter: Bool) -> Double {
        2 + (hasFooter ? headerFooterSize : 0)
    }

    private static func size(of headerFooter: HADashboardHeaderFooter?) -> Double {
        headerFooter == nil ? 0 : headerFooterSize
    }

    /// `computeCardFeatureRows`: beside the name there is room for the first one, and the rest go
    /// under it two to a row.
    private static func featureRows(count: Int, isInline: Bool) -> Double {
        guard isInline else { return Double(count) }
        let below = count - 1
        return below < 1 ? 0 : (Double(below) / Double(min(below, 2))).rounded(.up)
    }

    /// `hui-grid-card.getCardSize`.
    private static func gridSize(of grid: HADashboardStackCard, needsKeypad: (String) -> Bool) -> Double {
        let title: Double = grid.title == nil ? 0 : 1
        let columns = max(1, grid.columns)
        guard grid.isSquare ?? true else {
            let sizes = grid.cards.map { $0.masonrySize(needsKeypad: needsKeypad) }
            let rows = stride(from: 0, to: sizes.count, by: columns).map { start in
                sizes[start ..< min(start + columns, sizes.count)].max() ?? 0
            }
            return title + rows.reduce(0, +)
        }
        let rowHeights: [Int: Double] = [1: 5, 2: 3, 3: 2]
        let rowHeight = rowHeights[columns] ?? 1
        let rows: Double = grid.cards.count < columns ? 1 : Double(grid.cards.count) / Double(columns)
        return title + rows * rowHeight
    }

    /// How tall an aspect ratio (`16:9`, `16x9`, `50%`) makes something, as a percentage of its width.
    private static func heightPercentage(of ratio: String?, fallback: Double) -> Double {
        guard let ratio = ratio?.trimmingCharacters(in: .whitespaces), !ratio.isEmpty else { return fallback }
        if ratio.hasSuffix("%") {
            return Double(ratio.dropLast()).flatMap { $0 > 0 ? $0 : nil } ?? fallback
        }
        let sides = ratio.replacingOccurrences(of: ":", with: "x").split(separator: "x").compactMap { Double($0) }
        guard let width = sides.first, width > 0 else { return fallback }
        let height = sides.count > 1 ? sides[1] : 1
        return height > 0 ? 100 * height / width : fallback
    }

    private static func size(of kind: HADashboardEnergyCardKind) -> Double {
        switch kind {
        case .energyCompare, .energyDateSelection, .energyGridBalance, .unknown:
            return 1
        case .energySolarConsumedGauge, .energySelfSufficiencyGauge, .energyGridNeutralityGauge,
             .energyCarbonConsumedGauge:
            return 4
        case .energySankey, .powerSankey, .waterSankey, .waterFlowSankey, .gasSankey, .gasFlowSankey:
            return 5
        case .energyDistribution, .energyUsageGraph, .energySolarGraph, .energyGasGraph, .energyWaterGraph,
             .energyDevicesGraph, .energyDevicesDetailGraph, .energySourcesTable, .powerSourcesGraph:
            return 3
        }
    }
}
