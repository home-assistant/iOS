#if os(tvOS)
import SwiftUI

/// Draws a card with the view for its type. This is the one place that knows which view draws which
/// card; one the television has no view for says so in its place.
struct TVDashboardCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardCard

    var body: some View {
        content
            .dashboardTheme(named: card.raw["theme"]?.stringValue)
    }

    @ViewBuilder private var content: some View {
        let states = context.states
        switch card.content {
        case let .heading(heading):
            TVHeadingCardView(card: heading)
        case let .tile(tile):
            TVEntityTileView(TVEntityTile(tile), entity: states.observable(for: tile.entity))
        case let .button(button):
            if let entity = button.entity {
                TVEntityTileView(TVEntityTile(button, entity: entity), entity: states.observable(for: entity))
            } else {
                TVShortcutCardView(shortcut: TVShortcut(button, strings: context.strings))
            }
        case let .entity(entity):
            TVEntityTileView(TVEntityTile(entity), entity: states.observable(for: entity.entity))
        case let .sensor(sensor):
            TVEntityTileView(TVEntityTile(sensor), entity: states.observable(for: sensor.entity))
        case let .light(light):
            TVEntityTileView(TVEntityTile(light), entity: states.observable(for: light.entity))
        case let .gauge(gauge):
            TVEntityTileView(TVEntityTile(gauge), entity: states.observable(for: gauge.entity))
        case let .thermostat(thermostat):
            TVEntityTileView(
                TVEntityTile(entity: thermostat.entity, name: thermostat.name),
                entity: states.observable(for: thermostat.entity)
            )
        case let .humidifier(humidifier):
            TVEntityTileView(
                TVEntityTile(entity: humidifier.entity, name: humidifier.name),
                entity: states.observable(for: humidifier.entity)
            )
        case let .weatherForecast(weather):
            TVEntityTileView(TVEntityTile(weather), entity: states.observable(for: weather.entity))
        case let .alarmPanel(alarm):
            TVEntityTileView(TVEntityTile(entity: alarm.entity), entity: states.observable(for: alarm.entity))
        case let .plantStatus(plant):
            TVEntityTileView(TVEntityTile(entity: plant.entity), entity: states.observable(for: plant.entity))
        case let .alert(alert):
            TVEntityTileView(TVEntityTile(entity: alert.entity), entity: states.observable(for: alert.entity))
        case let .mediaControl(media):
            TVMediaCardView(card: media, entity: states.observable(for: media.entity))
        case let .pictureEntity(picture):
            TVPictureEntityCardView(card: picture, entity: states.observable(for: picture.entity))
        case let .picture(picture):
            TVPictureCardView(card: picture, entity: states.observable(for: picture.imageEntity ?? ""))
        case let .pictureGlance(glance):
            TVPictureGlanceCardView(
                card: glance,
                entity: states.observable(for: glance.entity ?? ""),
                imageEntity: states.observable(for: glance.imageEntity ?? "")
            )
        case let .pictureElements(picture):
            TVPictureElementsCardView(card: picture, states: states)
        case let .area(area):
            let registered = context.hass.area(area.area)
            TVAreaCardView(
                card: area,
                temperature: states.observable(for: registered?.temperatureEntityId ?? ""),
                humidity: states.observable(for: registered?.humidityEntityId ?? "")
            )
        case let .homeSummary(summary):
            TVHomeSummaryCardView(card: summary, states: states)
        case let .shortcut(shortcut):
            TVShortcutCardView(shortcut: TVShortcut(shortcut))
        case let .entities(entities):
            TVEntityListCardView(title: entities.title, rows: entities.entityRows)
        case let .glance(glance):
            TVEntityListCardView(title: glance.title, rows: glance.entities)
        case let .markdown(markdown):
            TVMarkdownCardView(card: markdown, config: card.raw)
        case let .emptyState(emptyState):
            TVMessageCardView(title: emptyState.title, message: emptyState.content)
        case .starting:
            TVMessageCardView(title: nil, message: context.strings.startingMessage)
        case .recoveryMode:
            TVMessageCardView(
                title: context.strings.recoveryModeHeader,
                message: context.strings.recoveryModeDescription
            )
        case let .toggleGroup(group):
            TVToggleGroupCardView(card: group, states: states)
        case let .historyGraph(graph):
            TVHistoryGraphCardView(card: graph)
        case let .statisticsGraph(graph):
            TVStatisticsGraphCardView(card: graph)
        case let .statistic(statistic):
            TVStatisticCardView(
                card: statistic,
                config: card.raw,
                entity: states.observable(for: statistic.entity)
            )
        case let .distribution(distribution):
            TVDistributionCardView(card: distribution, states: states)
        case let .calendar(calendar):
            TVCalendarCardView(card: calendar)
        case let .todoList(todo):
            TVTodoListCardView(card: todo, entity: states.observable(for: todo.entity ?? ""))
        case let .timerList(timers):
            TVTimerListCardView(card: timers, entity: states.observable(for: timers.entity ?? ""))
        case let .date(date):
            TVDateCardView(card: date)
        case let .map(map):
            TVMapCardView(card: map, states: states)
        case let .logbook(logbook):
            TVLogbookCardView(card: logbook)
        case let .entityFilter(filter):
            TVEntityFilterCardView(card: filter, raw: card.raw, states: states)
        case let .iframe(iframe):
            TVIframeCardView(card: iframe)
        case let .error(error):
            TVErrorCardView(card: error)
        case let .energy(energy):
            TVEnergyCardView(card: energy)
        case .clock:
            TVClockCardView()
        case let .conditional(conditional):
            TVDashboardConditional(conditions: conditional.conditions, states: states) {
                TVDashboardCardView(card: conditional.card)
            }
        case let .verticalStack(stack), let .horizontalStack(stack), let .grid(stack):
            // The remote goes through one grid more easily than through one inside another.
            TVDashboardCardsView(cards: stack.cards)
        case .repairs, .updates, .discoveredDevices:
            // Left out: see ``HADashboardCard/isOnTV(showsCustomCards:)``.
            EmptyView()
        default:
            TVUnsupportedCardView(type: card.type)
        }
    }
}

#Preview {
    TVDashboardCardView(card: TVDashboardPreviewFixtures.view.sections[0].cards[1])
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
