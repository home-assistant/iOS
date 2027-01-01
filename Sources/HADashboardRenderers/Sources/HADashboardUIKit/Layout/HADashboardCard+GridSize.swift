
extension HADashboardCard {
    /// The size the card takes in a section's grid: its own `grid_options` over what its type asks
    /// for, which is each frontend card's `getGridOptions`.
    var gridSize: HADashboardCardGridSize {
        HADashboardCardGridSize(options: gridOptions.merged(over: defaultGridOptions))
    }

    /// What the card's type asks for when the configuration says nothing.
    public var defaultGridOptions: HADashboardGridOptions {
        switch content {
        case .heading:
            return HADashboardGridOptions(columns: .full, rows: .auto, minColumns: 3)
        case let .tile(tile):
            return Self.tileGridOptions(
                isVertical: tile.isVertical,
                featureCount: Self.modelledCount(of: tile.features),
                isInline: tile.featuresPosition == .inline && !tile.isVertical
            )
        case let .area(area):
            var options = Self.tileGridOptions(
                isVertical: area.isVertical,
                featureCount: Self.modelledCount(of: area.features),
                isInline: false
            )
            if area.displayType != .compact, case let .count(rows) = options.rows {
                // The picture takes two more rows.
                options.rows = .count(rows + 2)
                options.minRows = rows + 2
            }
            return options
        case let .homeSummary(card):
            return Self.tileGridOptions(isVertical: card.isVertical)
        case let .shortcut(card):
            return Self.tileGridOptions(isVertical: card.isVertical)
        case let .repairs(card), let .updates(card), let .discoveredDevices(card):
            return Self.tileGridOptions(isVertical: card.isVertical)
        case let .conditional(conditional):
            return conditional.card.gridOptions.merged(over: conditional.card.defaultGridOptions)
        case .entities:
            return HADashboardGridOptions(columns: .count(12), rows: .auto, minColumns: 3)
        case let .button(button):
            // The frontend gives these cards a number of rows; here they are as tall as what they
            // show, which is what keeps a large text size from being cut off.
            let isLarge = button.showsIcon && (button.showsName || button.showsState)
            return HADashboardGridOptions(columns: .count(isLarge ? 6 : 3), rows: .auto, minColumns: 2)
        case .entity:
            return HADashboardGridOptions(columns: .count(6), rows: .count(2), minColumns: 6, minRows: 2)
        case let .sensor(sensor):
            // Two rows in the frontend, which squeezes the graph into what the value leaves of
            // them. Here a card with a graph is as tall as both need.
            return HADashboardGridOptions(
                columns: .count(6),
                rows: sensor.showsGraph ? .auto : .count(2),
                minColumns: 6,
                minRows: 2
            )
        case .thermostat, .humidifier, .weatherForecast:
            return HADashboardGridOptions(columns: .count(12), rows: .auto, minColumns: 6)
        case .alert:
            return Self.tileGridOptions(isVertical: false)
        case .toggleGroup:
            return HADashboardGridOptions(columns: .count(6), rows: .count(1), minColumns: 3, minRows: 1)
        case .clock:
            return HADashboardGridOptions(columns: .count(6), rows: .auto, minColumns: 3)
        case .calendar:
            // `hui-calendar-card.getGridOptions`, as tall as the view it shows rather than six rows.
            return HADashboardGridOptions(columns: .count(12), rows: .auto, minColumns: 4)
        case let .date(date):
            // `hui-date-card.getGridOptions`.
            switch date.dateSize {
            case .medium:
                return HADashboardGridOptions(
                    columns: .count(6),
                    rows: .count(2),
                    minColumns: 5,
                    minRows: date.title == nil ? 1 : 2,
                    maxRows: 4
                )
            case .large:
                return HADashboardGridOptions(
                    columns: .count(12),
                    rows: .count(3),
                    minColumns: 6,
                    minRows: 2,
                    maxRows: 4
                )
            case .small, .unknown, nil:
                return HADashboardGridOptions(
                    columns: .count(6),
                    rows: .count(1),
                    minColumns: 4,
                    minRows: 1,
                    maxRows: 4
                )
            }
        case let .entityFilter(filter):
            // The card it shows, as the frontend's `hui-card` sizes it.
            let inner = EntityFilterRules.innerCard(filter.card, entities: [])
            return inner.gridOptions.merged(over: inner.defaultGridOptions)
        case .error:
            // `hui-error-card.getGridOptions`, out of the editor's preview.
            return HADashboardGridOptions(columns: .count(6), rows: .count(1), minColumns: 6, minRows: 1)
        case .iframe:
            // `hui-iframe-card.getGridOptions`.
            return HADashboardGridOptions(columns: .full, rows: .count(4), minColumns: 3, minRows: 2)
        case .historyGraph:
            // `hui-history-graph-card.getGridOptions`.
            return HADashboardGridOptions(columns: .count(12), rows: .auto, minColumns: 6, minRows: 2)
        case .statisticsGraph:
            // `hui-statistics-graph-card.getGridOptions`.
            return HADashboardGridOptions(columns: .count(12), rows: .auto, minColumns: 6, minRows: 3)
        case .statistic:
            // `hui-statistic-card.getGridOptions`.
            return HADashboardGridOptions(columns: .count(6), rows: .count(2), minColumns: 6, minRows: 2)
        case .distribution:
            // `hui-distribution-card.getGridOptions`.
            return HADashboardGridOptions(columns: .count(12), rows: .auto, minColumns: 3)
        case .map:
            // `hui-map-card.getGridOptions`.
            return HADashboardGridOptions(columns: .full, rows: .count(4), minColumns: 6, minRows: 2)
        case .markdown, .emptyState, .pictureEntity, .mediaControl, .verticalStack, .horizontalStack, .grid,
             .picture, .glance, .gauge, .light, .logbook, .starting, .recoveryMode, .alarmPanel, .energy,
             .pictureElements, .pictureGlance, .plantStatus, .timerList, .todoList,
             .unknown:
            // No `getGridOptions` in the frontend: the full width of one section column, and as
            // tall as the content.
            return HADashboardGridOptions()
        }
    }

    /// `hui-tile-card`'s sizing, which every tile-shaped card repeats.
    /// How many of a card's features take room on it: all of them, since one with no native
    /// control yet is drawn as a note in the room it would take.
    private static func modelledCount(of features: [HADashboardCardFeature]) -> Int {
        features.count
    }

    private static func tileGridOptions(
        isVertical: Bool,
        featureCount: Int = 0,
        isInline: Bool = false
    ) -> HADashboardGridOptions {
        var rows = 1
        var minColumns = 6
        if featureCount > 0 {
            if isInline {
                // The first feature sits beside the name; the rest go under it two to a row: the
                // frontend's `computeCardFeatureRows`.
                minColumns = 12
                let below = featureCount - 1
                rows += below == 0 ? 0 : Int((Double(below) / Double(min(below, 2))).rounded(.up))
            } else {
                rows += featureCount
            }
        }
        if isVertical {
            rows += 1
            minColumns = 3
        }
        return HADashboardGridOptions(columns: .count(6), rows: .count(rows), minColumns: minColumns, minRows: rows)
    }
}
