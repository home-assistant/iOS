#if os(tvOS)
extension HADashboardCard {
    /// How many of the screen's columns the card takes.
    ///
    /// Cards that are tile-shaped keep the frontend's proportions. A card that would fill a section
    /// in the browser takes half the screen, and a heading the whole of it.
    var tvColumns: Int {
        switch (content, gridOptions.columns) {
        case (.heading, _), (_, .full):
            return TVDashboardMetrics.columns
        case let (.energy(energy), _) where energy.kind == .energyDateSelection:
            // A row of buttons, which needs the whole of it.
            return TVDashboardMetrics.columns
        case let (.conditional(conditional), nil):
            return conditional.card.tvColumns
        case let (_, .count(count)):
            // Under a quarter of the screen a card has no room for text read from across the room.
            return min(max(count, Self.minimumColumns), TVDashboardMetrics.columns)
        case (_, nil):
            return defaultTVColumns
        }
    }

    /// How many rows the card is given, for the cards whose content grows into them (a picture, a
    /// map). A tile is one row whatever it asks for: in the browser the others are for its features,
    /// which on a television are in the entity's details.
    var tvRows: Int? {
        if !isTile, case let .count(count) = gridOptions.rows {
            return count
        }
        return nil
    }

    /// Whether it is always one row high.
    var isOneRowTile: Bool {
        if case .conditional = content {
            return false
        }
        return isTile
    }

    private static let minimumColumns = 6

    /// Whether the card is drawn as a tile.
    private var isTile: Bool {
        switch content {
        case .tile, .area, .homeSummary, .shortcut, .repairs, .updates, .discoveredDevices, .button, .entity,
             .sensor, .light, .thermostat, .humidifier, .gauge, .weatherForecast, .alert, .plantStatus, .alarmPanel,
             .toggleGroup:
            return true
        case let .conditional(conditional):
            return conditional.card.isTile
        default:
            return false
        }
    }

    private var defaultTVColumns: Int {
        switch content {
        // A month needs the screen; a list of events reads as any other list.
        case let .calendar(calendar) where !calendar.isList:
            return TVDashboardMetrics.columns
        case let .energy(energy):
            return energy.kind.tvColumns
        case .clock, .date, .statistic:
            return Self.minimumColumns
        case .entityFilter, .pictureElements, .markdown, .emptyState, .verticalStack, .horizontalStack, .grid,
             .starting,
             .recoveryMode,
             .glance:
            return TVDashboardMetrics.columns
        default:
            return isTile ? Self.minimumColumns : TVDashboardMetrics.sectionColumns
        }
    }
}
#endif
