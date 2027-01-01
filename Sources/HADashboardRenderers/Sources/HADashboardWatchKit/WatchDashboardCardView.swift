#if os(watchOS)
import HADashboardKit
import SwiftUI

/// Draws a card with the view for its type. This is the one place that knows which view draws which card;
/// what has no place on a watch is left out before it gets here (``HADashboardCard/isOnWatch``).
struct WatchDashboardCardView: View {
    @EnvironmentObject private var context: DashboardContext
    let card: HADashboardCard

    var body: some View {
        content
            .dashboardTheme(named: card.raw["theme"]?.stringValue)
    }

    @ViewBuilder private var content: some View {
        let states = context.states
        if let tile = WatchEntityTile(card.content) {
            WatchEntityTileView(tile, entity: states.observable(for: tile.entity))
        } else {
            switch card.content {
            case let .heading(heading):
                WatchHeadingCardView(card: heading)
            case let .area(area):
                let registered = context.hass.area(area.area)
                WatchAreaCardView(
                    card: area,
                    temperature: states.observable(for: registered?.temperatureEntityId ?? ""),
                    humidity: states.observable(for: registered?.humidityEntityId ?? "")
                )
            case let .homeSummary(summary):
                WatchHomeSummaryCardView(card: summary, states: states)
            case let .shortcut(shortcut):
                WatchShortcutCardView(shortcut)
            case let .button(button):
                WatchShortcutCardView(button)
            case let .entities(entities):
                WatchEntityListCardView(title: entities.title, rows: entities.entityRows)
            case let .glance(glance):
                WatchEntityListCardView(title: glance.title, rows: glance.entities)
            case let .toggleGroup(group):
                WatchToggleGroupCardView(card: group, states: states)
            case let .markdown(markdown):
                WatchMarkdownCardView(card: markdown)
            case let .emptyState(emptyState):
                WatchMessageCardView(title: emptyState.title, message: emptyState.content)
            case .starting:
                WatchMessageCardView(title: nil, message: context.strings.startingMessage)
            case .recoveryMode:
                WatchMessageCardView(
                    title: context.strings.recoveryModeHeader,
                    message: context.strings.recoveryModeDescription
                )
            case let .conditional(conditional):
                WatchDashboardConditional(conditions: conditional.conditions, states: states) {
                    WatchDashboardCardView(card: conditional.card)
                }
            case let .verticalStack(stack), let .horizontalStack(stack), let .grid(stack):
                WatchDashboardCardsView(cards: stack.cards)
            default:
                EmptyView()
            }
        }
    }
}

#Preview {
    WatchDashboardCardView(card: WatchDashboardPreviewFixtures.view.sections[0].cards[1])
        .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
