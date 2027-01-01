#if os(tvOS)
import SwiftUI

/// One switch for several entities, on while any of them is.
struct TVToggleGroupCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardToggleGroupCard

    init(card: HADashboardToggleGroupCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        let isOn = card.entities.compactMap(states.entity).contains { context.presenter.isActive($0) }
        let action = isOn ? strings.turnOff : strings.turnOn
        TVTile(
            icon: isOn ? .powerIcon : .powerOffIcon,
            color: isOn ? theme.color(named: card.color) ?? theme.color(.primary) : theme.color(.secondaryText),
            primary: card.title ?? action,
            secondary: card.title == nil ? nil : action,
            action: {
                // One call for the group, so that its entities change together.
                context.setPower(!isOn, entityIds: card.entities)
            }
        )
    }
}

#Preview {
    TVToggleGroupCardView(
        card: HADashboardToggleGroupCard(value: ["entities": ["light.ceiling", "light.floor_lamp"]]),
        states: TVDashboardPreviewFixtures.context.states
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
