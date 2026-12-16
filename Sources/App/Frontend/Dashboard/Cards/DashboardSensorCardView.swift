import Shared
import SwiftUI

/// The `sensor` card: a sensor's value, over a line of its recent past when the card asks for one.
struct DashboardSensorCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var history: [Double] = []

    private let card: HADashboardSensorCard

    init(card: HADashboardSensorCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let number = state.flatMap { Double($0.state) }
        HASensorCard(
            name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                ?? presenter.name(entityId: card.entity, entity: state),
            icon: presenter.icon(entityId: card.entity, entity: state, override: card.icon),
            // The icon is the colour of an icon that stands for no state; the line is the theme's
            // accent, unless the card names a colour for both.
            color: DashboardColor.color(named: card.color) ?? FrontendColors.stateIconColor.color,
            value: number.map(DashboardEntityPresenter.format) ?? state.map(presenter.stateText)
                ?? L10n.NativeHome.entityNotFound,
            unit: number == nil ? nil : card.unit ?? state?.attributes.dictionary["unit_of_measurement"] as? String,
            // The value the sensor has now ends the line.
            history: history.isEmpty ? [] : history + [number].compactMap { $0 },
            graphColor: DashboardColor.color(named: card.color) ?? FrontendColors.accentColor.color,
            onTap: { context.run(.moreInfo(entityId: card.entity)) }
        )
        .task(id: card.entity) {
            guard card.showsGraph else {
                return
            }
            history = await context.loadHistory(card.entity, card.hoursToShow)
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(
        yaml: "type: sensor\nentity: sensor.living_room_temperature\ngraph: line"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
