import HAKit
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
        if let state = entity.entity {
            if let reading = GaugeReading(card: card, entity: state, presenter: presenter) {
                gauge(reading, name: name(of: state))
            } else {
                HAMessageCard(header: name(of: state), message: presenter.stateText(state))
            }
        } else {
            HAMessageCard(header: card.entity, message: context.strings.entityNotFound)
        }
    }

    private func name(of state: HAEntity) -> String {
        context.presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
            ?? context.presenter.name(entityId: card.entity, entity: state)
    }

    private func gauge(_ reading: GaugeReading, name: String) -> some View {
        HAGaugeCard(
            name: name,
            value: reading.value,
            min: card.min,
            max: max(card.max, card.min + 1),
            valueText: reading.text,
            levels: reading.levels.map { HAGaugeLevel(level: $0.from, color: Self.color(named: $0.colorName)) },
            showsNeedle: card.hasNeedle,
            color: Self.color(named: reading.colorName)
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

    private static func color(named name: String?) -> Color {
        DashboardColor.color(named: name) ?? .haInfoColor
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(
        yaml: "type: gauge\nentity: sensor.living_room_humidity\nseverity:\n  green: 30\n  yellow: 60\n  red: 80"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
