#if os(watchOS)
import HADashboardKit
import HAIconicKit
import SwiftUI

/// One switch for several entities, on while any of them is.
struct WatchToggleGroupCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var states: DashboardStateStore
    private let card: HADashboardToggleGroupCard

    init(card: HADashboardToggleGroupCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        let isOn = card.entities.compactMap(states.entity).contains { context.presenter.isActive($0) }
        let action = isOn ? context.strings.turnOff : context.strings.turnOn
        WatchTile(
            icon: isOn ? .powerIcon : .powerOffIcon,
            color: isOn ? theme.color(named: card.color) ?? theme.color(.primary) : theme.color(.secondaryText),
            primary: card.title ?? action,
            secondary: card.title == nil ? nil : action,
            staleLabel: card.entities.contains(where: states.isStale) ? context.strings.staleState : nil,
            onIconTap: {
                // One call for the group, so that its entities change together.
                context.setPower(!isOn, entityIds: card.entities)
            }
        )
        .updatesEntities(card.entities)
    }
}

#Preview {
    WatchToggleGroupCardView(
        card: HADashboardToggleGroupCard(value: ["entities": ["light.ceiling", "light.floor_lamp"]]),
        states: WatchDashboardPreviewFixtures.context.states
    )
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
