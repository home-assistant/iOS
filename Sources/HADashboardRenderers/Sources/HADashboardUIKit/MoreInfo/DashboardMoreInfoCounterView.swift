import HAKit
import SwiftUI

/// A counter's details: its row, and the buttons that count up, count down and start over. The
/// app's side of the frontend's `more-info-counter`.
struct DashboardMoreInfoCounterView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        let attributes = entity.attributes.dictionary
        let call: (Service) -> Void = { service in
            context.callService(domain: .counter, service: service, entityId: entity.entityId)
        }
        // `state-card-content { margin-bottom: var(--ha-space-4) }`
        VStack(spacing: DesignSystem.Spaces.two) {
            DashboardMoreInfoStateView(entity: entity, now: now)
            HAMoreInfoCounter(actions: [
                HAMoreInfoAction(
                    id: Service.increment.rawValue,
                    title: context.strings.counterIncrement,
                    isDisabled: !CounterRules.canIncrement(state: entity.state, attributes: attributes)
                ) { call(.increment) },
                HAMoreInfoAction(
                    id: Service.decrement.rawValue,
                    title: context.strings.counterDecrement,
                    isDisabled: !CounterRules.canDecrement(state: entity.state, attributes: attributes)
                ) { call(.decrement) },
                HAMoreInfoAction(
                    id: Service.reset.rawValue,
                    title: context.strings.counterReset,
                    isDisabled: EntityActivityState(rawValue: entity.state) == .unavailable
                ) { call(.reset) },
            ])
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("counter.visitors", "3", ["minimum": 0, "maximum": 10]) {
        DashboardMoreInfoCounterView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
