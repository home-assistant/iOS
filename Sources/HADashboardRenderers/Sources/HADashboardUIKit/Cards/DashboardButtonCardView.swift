import HAKit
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

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let entityId = card.entity
        let name = presenter.text(card.name, defaultParts: [], entityId: entityId ?? "", entity: state)
            ?? entityId.map { presenter.name(entityId: $0, entity: state) }
        let isToggle = entityId.flatMap(Domain.init(entityId:))?.togglesOnTap ?? false
        HAButtonCard(
            name: card.showsName ? name : nil,
            icon: card.showsIcon ? presenter.icon(entityId: entityId ?? "", entity: state, override: card.icon) : nil,
            color: color(of: state),
            state: card.showsState ? state.map(presenter.stateText) : nil,
            action: {
                context.run(
                    card.tapAction,
                    entityId: entityId,
                    fallback: isToggle ? .toggle : .moreInfo(entityId: nil),
                    doubleTap: card.doubleTapAction
                )
            }
        )
        .haHoldAction(context.hold(card.holdAction, entityId: entityId), isOverButton: true)
    }

    /// The icon's colour: the state's unless the card names one or turns the state's off. A button
    /// with no entity has the colour of an icon that stands for no state.
    private func color(of state: HAEntity?) -> Color {
        let atRest = FrontendColors.stateIconColor.color
        guard card.entity != nil else {
            return DashboardColor.color(named: card.color) ?? atRest
        }
        guard card.usesStateColor != false, card.color != "none" else {
            return atRest
        }
        guard let named = card.color, named != "state" else {
            return context.presenter.badgeColor(entity: state)
        }
        return context.presenter.color(entity: state, override: named)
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
