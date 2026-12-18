import SwiftUI

/// The `gauge` card: a number on a dial.
struct DashboardGaugeCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let card: HADashboardGaugeCard

    init(card: HADashboardGaugeCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let value = card.attribute.map { (attributes[$0] as? NSNumber)?.doubleValue } ?? state
            .flatMap { Double($0.state) }
        let unit = card.unit ?? (card.attribute == nil ? attributes["unit_of_measurement"] as? String : nil)
        let name = presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
            ?? presenter.name(entityId: card.entity, entity: state)
        let levels = card.segments.map { segment in
            HAGaugeLevel(level: segment.from, color: DashboardColor.color(named: segment.color) ?? .haPrimary)
        }
        HAGaugeCard(
            name: name,
            value: value ?? card.min,
            min: card.min,
            max: max(card.max, card.min + 1),
            valueText: value
                .map { [context.presenter.format($0), unit].compactMap { $0 }.joined(separator: " ") }
                ?? state.map(presenter.stateText) ?? context.strings.entityNotFound,
            levels: card.hasNeedle ? levels : [],
            // Without a needle the arc is one colour: that of the band the value has reached.
            color: levels.last { $0.level <= (value ?? card.min) }?.color ?? .haPrimary
        )
        .contentShape(Rectangle())
        .onTapGesture {
            context.run(
                card.tapAction,
                entityId: card.entity,
                fallback: .moreInfo(entityId: nil),
                doubleTap: card.doubleTapAction
            )
        }
        .haHoldAction(context.hold(card.holdAction, entityId: card.entity))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(
        yaml: "type: gauge\nentity: sensor.living_room_humidity\nseverity:\n  green: 30\n  yellow: 60\n  red: 80"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
