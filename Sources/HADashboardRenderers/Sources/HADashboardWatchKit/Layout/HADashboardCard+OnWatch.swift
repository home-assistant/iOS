#if os(watchOS)
import HADashboardKit

extension HADashboardCard {
    /// Whether the card has a place on a watch.
    ///
    /// A card about entities has, as those entities. One that draws something else (a map, a graph, a web
    /// page) has no room to, and the summaries of repairs, updates and discovered devices only lead to
    /// settings pages. They are left out rather than named: there is little screen to say so on.
    var isOnWatch: Bool {
        switch content {
        case .heading, .tile, .button, .entity, .sensor, .light, .gauge, .thermostat, .humidifier, .weatherForecast,
             .alarmPanel, .plantStatus, .alert, .mediaControl, .pictureEntity, .area, .homeSummary, .shortcut,
             .entities, .glance, .toggleGroup, .markdown, .emptyState, .starting, .recoveryMode:
            return true
        case let .conditional(conditional):
            return conditional.card.isOnWatch
        case let .verticalStack(stack), let .horizontalStack(stack), let .grid(stack):
            return stack.cards.contains(where: \.isOnWatch)
        default:
            return false
        }
    }

    var isHeading: Bool {
        if case .heading = content {
            return true
        }
        return false
    }

    /// How many of the watch's two columns the card takes. What leads to another page (an area, a
    /// summary) is short enough to share a row; an entity needs it whole for its name and its state.
    var watchColumns: Int {
        switch content {
        case .area, .homeSummary, .shortcut:
            return 1
        case let .conditional(conditional):
            return conditional.card.watchColumns
        case .button:
            return entityId == nil ? 1 : WatchDashboardMetrics.columns
        default:
            return WatchDashboardMetrics.columns
        }
    }
}
#endif
