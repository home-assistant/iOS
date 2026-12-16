import HAKit
import Shared
import SwiftUI

/// The details of a fan: its speed, or a switch for a fan that only turns on and off. The app's
/// side of the frontend's `more-info-fan`.
struct DashboardMoreInfoFanView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var control = DashboardControlValue()

    let entity: HAEntity
    let now: Date

    /// `FanEntityFeature.SET_SPEED`.
    private static let setSpeedFeature = 1

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let isOn = entity.state == "on"
        // A fan that is off reads as zero whatever speed it remembers.
        let percentage = isOn ? attributes.number("percentage") ?? 0 : 0
        let speed: HAMoreInfoFan.Speed = attributes.supports(Self.setSpeedFeature)
            ? .percentage(
                Binding(
                    get: { control.value },
                    set: { newValue in
                        control.set(newValue) { value in
                            context.callService(
                                domain: "fan",
                                service: "set_percentage",
                                entityId: entity.entityId,
                                data: ["percentage": .number(value)]
                            )
                        }
                    }
                ),
                step: max(attributes.number("percentage_step") ?? 1, 1)
            )
            : .toggle
        HAMoreInfoFan(
            state: context.presenter.text(
                nil,
                defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: "fan"),
                entityId: entity.entityId,
                entity: entity
            ) ?? context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now,
            isOn: Binding(
                get: { isOn },
                set: { context.callService(
                    domain: "fan",
                    service: $0 ? "turn_on" : "turn_off",
                    entityId: entity.entityId
                ) }
            ),
            speed: speed,
            color: context.presenter.color(entity: entity),
            isUnavailable: entity.state == "unavailable"
        )
        .onAppear { control.sync(percentage) }
        .onChange(of: percentage) { control.sync($0) }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("fan.ceiling") {
        DashboardMoreInfoFanView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
