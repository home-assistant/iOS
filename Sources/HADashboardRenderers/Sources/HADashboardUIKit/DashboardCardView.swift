import SwiftUI

/// Draws a card of a dashboard with the native view for its type.
///
/// This is the one place that knows which view draws which card. A card the app has no native
/// view for is drawn as a note saying so.
struct DashboardCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardEnergyCards) private var energyCards

    let card: HADashboardCard

    var body: some View {
        // A card can name a theme of its own (`theme:`), which it is drawn in.
        content
            .dashboardTheme(card.raw["theme"]?.stringValue)
    }

    @ViewBuilder private var content: some View {
        let states = context.states
        switch card.content {
        case let .heading(heading):
            DashboardHeadingCardView(card: heading)
        case let .tile(tile):
            DashboardTileCardView(card: tile, entity: states.observable(for: tile.entity))
        case let .area(area):
            let registered = context.hass.area(area.area)
            DashboardAreaCardView(
                card: area,
                temperature: states.observable(for: registered?.temperatureEntityId ?? ""),
                humidity: states.observable(for: registered?.humidityEntityId ?? "")
            )
        case let .homeSummary(summary):
            DashboardHomeSummaryCardView(card: summary, states: states)
        case let .shortcut(shortcut):
            DashboardShortcutCardView(card: shortcut)
        case let .repairs(summary):
            DashboardSystemSummaryCardView(kind: .repairs, card: summary, states: states)
        case let .updates(summary):
            DashboardSystemSummaryCardView(kind: .updates, card: summary, states: states)
        case let .discoveredDevices(summary):
            DashboardSystemSummaryCardView(kind: .discoveredDevices, card: summary, states: states)
        case let .markdown(markdown):
            DashboardMarkdownCardView(card: markdown, config: card.raw)
        case let .emptyState(emptyState):
            DashboardEmptyStateCardView(card: emptyState)
        case let .conditional(conditional):
            DashboardConditional(conditions: conditional.conditions, states: states) {
                DashboardCardView(card: conditional.card)
            }
        case let .pictureEntity(picture):
            DashboardPictureEntityCardView(card: picture, entity: states.observable(for: picture.entity))
        case let .mediaControl(media):
            DashboardMediaControlCardView(card: media, entity: states.observable(for: media.entity))
        case let .entities(entities):
            DashboardEntitiesCardView(card: entities, states: states)
        case let .verticalStack(stack):
            DashboardStackCardView(stack: stack, arrangement: .vertical)
        case let .horizontalStack(stack):
            DashboardStackCardView(stack: stack, arrangement: .horizontal)
        case let .grid(stack):
            DashboardStackCardView(stack: stack, arrangement: .grid)
        case let .button(button):
            DashboardButtonCardView(card: button, entity: states.observable(for: button.entity ?? ""))
        case let .entity(entity):
            DashboardEntityCardView(card: entity, entity: states.observable(for: entity.entity))
        case let .glance(glance):
            DashboardGlanceCardView(card: glance, states: states)
        case let .gauge(gauge):
            DashboardGaugeCardView(card: gauge, entity: states.observable(for: gauge.entity))
        case let .light(light):
            DashboardLightCardView(card: light, entity: states.observable(for: light.entity))
        case let .thermostat(thermostat):
            DashboardThermostatCardView(card: thermostat, entity: states.observable(for: thermostat.entity))
        case let .sensor(sensor):
            DashboardSensorCardView(card: sensor, entity: states.observable(for: sensor.entity))
        case let .weatherForecast(weather):
            DashboardWeatherForecastCardView(card: weather, entity: states.observable(for: weather.entity))
        case let .clock(clock):
            DashboardClockCardView(card: clock)
        case let .picture(picture):
            DashboardPictureCardView(card: picture, entity: states.observable(for: picture.imageEntity ?? ""))
        case let .toggleGroup(group):
            DashboardToggleGroupCardView(card: group, states: states)
        case let .alert(alert):
            DashboardAlertCardView(card: alert, entity: states.observable(for: alert.entity))
        case let .logbook(logbook):
            DashboardLogbookCardView(card: logbook)
        case .starting:
            HAStartingCard(message: context.strings.startingMessage)
        case .recoveryMode:
            HAMessageCard(
                header: context.strings.recoveryModeHeader,
                message: context.strings.recoveryModeDescription
            )
        case let .iframe(iframe):
            DashboardIframeCardView(card: iframe)
        case let .alarmPanel(alarm):
            DashboardAlarmPanelCardView(card: alarm, entity: states.observable(for: alarm.entity))
        case let .plantStatus(plant):
            DashboardPlantStatusCardView(card: plant, entity: states.observable(for: plant.entity))
        case let .pictureGlance(glance):
            DashboardPictureGlanceCardView(card: glance, states: states)
        case let .historyGraph(graph):
            DashboardHistoryGraphCardView(card: graph)
        case let .statisticsGraph(graph):
            DashboardStatisticsGraphCardView(card: graph)
        case let .statistic(statistic):
            DashboardStatisticCardView(
                card: statistic,
                config: card.raw,
                entity: states.observable(for: statistic.entity)
            )
        case let .distribution(distribution):
            DashboardDistributionCardView(card: distribution, states: states)
        case let .energy(energy):
            if let energyCards {
                energyCards.draw(energy)
            } else {
                DashboardUnsupportedCardView(type: card.type)
            }
        case let .map(map):
            DashboardMapCardView(card: map, states: states)
        case let .humidifier(humidifier):
            DashboardHumidifierCardView(card: humidifier, entity: states.observable(for: humidifier.entity))
        case let .calendar(calendar):
            DashboardCalendarCardView(card: calendar)
        case let .timerList(timers):
            DashboardTimerListCardView(card: timers, entity: states.observable(for: timers.entity ?? ""))
        case let .date(date):
            DashboardDateCardView(card: date)
        case let .entityFilter(filter):
            DashboardEntityFilterCardView(card: filter, raw: card.raw, states: states)
        case let .error(error):
            DashboardErrorCardView(card: error)
        case let .pictureElements(picture):
            DashboardPictureElementsCardView(card: picture, states: states)
        case let .todoList(todo):
            DashboardTodoListCardView(card: todo, entity: states.observable(for: todo.entity ?? ""))
        case .unknown:
            // Read by the parser and with no native view yet, or a custom card: said in place.
            DashboardUnsupportedCardView(type: card.type)
        }
    }
}

#Preview {
    ScrollView {
        VStack {
            DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: tile\nentity: light.ceiling"))
            DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: heading\nheading: Living room"))
            DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: custom:button-card"))
        }
        .padding()
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
