import HAKit
import SwiftUI

/// A timer's details: how much of it is left, how long to run it for, and the buttons that
/// start, pause, cancel and finish it. The app's side of the frontend's `more-info-timer`.
struct DashboardMoreInfoTimerView: View {
    @EnvironmentObject private var context: DashboardContext
    /// How long the timer is started for, which opens on what it is set to.
    @State private var duration: HATimeComponents?

    let entity: HAEntity
    let now: Date

    var body: some View {
        let attributes = entity.attributes.dictionary
        let configured = Self.components(seconds: TimerRules.duration(attributes: attributes) ?? 0)
        let call: (Service, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: .timer, service: service, entityId: entity.entityId, data: data)
        }
        HAMoreInfoTimer(
            display: TimerRules.display(
                state: entity.state,
                stateText: context.presenter.stateText(entity),
                remaining: TimerRules.remaining(state: entity.state, attributes: attributes, now: now)
            ),
            lastChanged: entity.lastChanged,
            now: now,
            state: HAMoreInfoTimer.Status(rawValue: entity.state) ?? .idle,
            duration: Binding(get: { duration ?? configured }, set: { duration = $0 }),
            onStart: {
                let chosen = duration ?? configured
                let seconds = chosen.hours * 3600 + chosen.minutes * 60 + chosen.seconds
                call(.start, ["duration": .string(TimerRules.durationText(seconds: seconds))])
            },
            onPause: { call(.pause, [:]) },
            onResume: { call(.start, [:]) },
            onCancel: { call(.cancel, [:]) },
            onFinish: { call(.finish, [:]) }
        )
    }

    private static func components(seconds: Int) -> HATimeComponents {
        HATimeComponents(hours: seconds / 3600, minutes: seconds % 3600 / 60, seconds: seconds % 60)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("timer.laundry", "idle", ["duration": "0:30:00"]) {
        DashboardMoreInfoTimerView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
