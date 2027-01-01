import HAKit
import SwiftUI

/// The `entity` card: one entity's state, or one of its attributes, in large type.
struct DashboardEntityCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let card: HADashboardEntityCard

    init(card: HADashboardEntityCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        // A number is shown apart from its unit, which is set smaller beside it.
        let number = card.attribute == nil ? state.flatMap { Double($0.state) } : nil
        let unit = card.unit ?? state?.attributes.dictionary["unit_of_measurement"] as? String
        let text = card.attribute.map { attribute in
            presenter.text(.parts([.attribute(attribute)]), defaultParts: [], entityId: card.entity, entity: state)
        } ?? state.map(presenter.stateText)
        HAEntityCard(
            name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                ?? presenter.name(entityId: card.entity, entity: state),
            icon: presenter.icon(entityId: card.entity, entity: state, override: card.icon),
            color: color(of: state),
            value: number.map(context.presenter.format) ?? text ?? context.strings.entityNotFound,
            unit: number == nil ? (card.attribute == nil ? nil : card.unit) : unit,
            onTap: { context.run(
                card.tapAction,
                entityId: card.entity,
                fallback: .moreInfo(entityId: nil),
                doubleTap: card.doubleTapAction
            ) }
        )
        .haHoldAction(context.hold(card.holdAction, entityId: card.entity))
    }

    /// The icon's colour, which says nothing of the state unless the card asks for it. Only a
    /// light's does on its own.
    private func color(of state: HAEntity?) -> Color {
        if let named = card.color, named != "state", named != "none" {
            return context.presenter.color(entity: state, override: named)
        }
        let isLight = DashboardEntityState.domain(of: card.entity) == Domain.light.rawValue
        guard card.color != "none", card.color == "state" || card.usesStateColor ?? isLight else {
            return FrontendColors.stateIconColor.color
        }
        return context.presenter.badgeColor(entity: state)
    }
}

#Preview {
    VStack {
        DashboardCardView(card: DashboardPreviewFixtures.card(
            yaml: "type: entity\nentity: sensor.living_room_temperature"
        ))
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: entity\nentity: lock.front_door"))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
