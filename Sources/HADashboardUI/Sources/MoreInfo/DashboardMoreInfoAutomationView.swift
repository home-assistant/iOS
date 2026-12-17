import HAKit
import SwiftUI

/// An automation's details: its row with the switch that enables it, when it last ran, and a
/// button to run its actions. The app's side of the frontend's `more-info-automation`.
struct DashboardMoreInfoAutomationView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        // `state-card-content { margin-bottom: var(--ha-space-4) }`
        VStack(spacing: DesignSystem.Spaces.two) {
            DashboardMoreInfoStateView(entity: entity, now: now)
            HAMoreInfoAutomation(
                lastTriggeredLabel: context.strings.automationLastTriggered,
                lastTriggered: (entity.attributes.dictionary["last_triggered"] as? String)
                    .flatMap(WeatherPresentation.date(from:)),
                now: now,
                runTitle: context.strings.automationTrigger,
                isUnavailable: EntityActivityState(rawValue: entity.state) == .unavailable
            ) {
                context.callService(domain: .automation, service: .trigger, entityId: entity.entityId)
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("automation.morning", "on", ["friendly_name": "Morning lights"]) {
        DashboardMoreInfoAutomationView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
