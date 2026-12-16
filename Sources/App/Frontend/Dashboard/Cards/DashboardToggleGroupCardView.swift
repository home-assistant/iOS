import Shared
import SwiftUI

/// The `toggle-group` card: one switch for several entities, on while any of them is.
struct DashboardToggleGroupCardView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The card follows every entity it switches, so it is redrawn with the dashboard's aggregate
    /// cards rather than for each of them.
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardToggleGroupCard

    init(card: HADashboardToggleGroupCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        let entities = card.entities.compactMap(states.entity)
        let isOn = entities.contains { context.presenter.isActive($0) }
        HAControlSwitch(
            isOn: Binding(
                get: { isOn },
                set: { isOn in
                    // One call for the group, so that its entities change together.
                    context.perform(.performAction(HADashboardServiceCall(
                        domain: "homeassistant",
                        service: isOn ? "turn_on" : "turn_off",
                        target: ["entity_id": HADashboardValue(card.entities)]
                    )))
                }
            ),
            iconOn: .powerIcon,
            iconOff: .powerOffIcon,
            isDisabled: entities.isEmpty || entities.allSatisfy { $0.state == "unavailable" },
            label: isOn
                ? HADesignSystemEnvironment.current.strings.turnOff
                : HADesignSystemEnvironment.current.strings.turnOn,
            onColor: DashboardColor.color(named: card.color) ?? .haPrimary,
            thickness: HADashboardGrid.sectionRowHeight
        )
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(
        yaml: "type: toggle-group\ncolor: amber\nentities:\n  - light.ceiling\n  - light.floor_lamp"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
