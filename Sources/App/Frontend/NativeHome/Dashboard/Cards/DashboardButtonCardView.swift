import Shared
import SwiftUI

/// The `button` card: an icon over a name, which acts on a tap. The card may have no entity at
/// all, and then it is its icon, its name and its action.
struct DashboardButtonCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let card: HADashboardButtonCard

    init(card: HADashboardButtonCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    /// The domains a tap toggles when the card names no action: the frontend's `DOMAINS_TOGGLE`.
    private static let toggleDomains: Set<String> = [
        "automation", "fan", "group", "humidifier", "input_boolean", "light", "switch", "valve",
    ]

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let entityId = card.entity
        let name = presenter.text(card.name, defaultParts: [], entityId: entityId ?? "", entity: state)
            ?? entityId.map { presenter.name(entityId: $0, entity: state) }
        let isToggle = entityId.map { Self.toggleDomains.contains(DashboardEntityState.domain(of: $0)) } ?? false
        HAButtonCard(
            name: card.showsName ? name : nil,
            icon: card.showsIcon ? presenter.icon(entityId: entityId ?? "", entity: state, override: card.icon) : nil,
            // A button with no entity has the colour of an icon that stands for no state.
            color: entityId == nil
                ? DashboardColor.color(named: card.color) ?? FrontendColors.stateIconColor.color
                : presenter.color(entity: state, override: card.color),
            state: card.showsState ? state.map(presenter.stateText) : nil,
            action: {
                context.run(
                    card.tapAction,
                    entityId: entityId,
                    fallback: isToggle ? .toggle : .moreInfo(entityId: nil)
                )
            }
        )
    }
}

#Preview {
    HStack {
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: button\nentity: light.ceiling"))
        DashboardCardView(card: DashboardPreviewFixtures.card(
            yaml: "type: button\nname: Settings\nicon: mdi:cog\ntap_action:\n  action: navigate\n  navigation_path: /config"
        ))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
