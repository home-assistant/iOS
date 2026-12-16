import HAKit
import Shared
import SwiftUI

/// The details of a number the user sets: a slider or a box, as the entity asks. The app's side of
/// the frontend's `more-info-number` and `more-info-input_number`.
struct DashboardMoreInfoNumberView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var control = DashboardControlValue()

    let entity: HAEntity
    let now: Date

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let value = Double(entity.state) ?? 0
        HAMoreInfoNumber(
            name: context.presenter.name(entityId: entity.entityId, entity: entity),
            icon: context.presenter.icon(entityId: entity.entityId, entity: entity),
            lastChanged: entity.lastChanged,
            now: now,
            value: Binding(
                get: { control.value },
                set: { newValue in
                    control.set(newValue) { value in
                        context.callService(
                            domain: Domain(rawValue: entity.domain) ?? .number,
                            service: .setValue,
                            entityId: entity.entityId,
                            data: ["value": .number(value)]
                        )
                    }
                }
            ),
            scale: HASliderScale(
                min: attributes.number("min") ?? 0,
                max: attributes.number("max") ?? 100,
                step: attributes.number("step") ?? 1
            ),
            unit: attributes.string("unit_of_measurement"),
            mode: attributes.string("mode") == "box" ? .box : .slider,
            isUnavailable: Double(entity.state) == nil
        )
        .onAppear { control.sync(value) }
        .onChange(of: value) { control.sync($0) }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("input_number.volume", "40", [
        "friendly_name": "Volume",
        "min": 0,
        "max": 100,
        "step": 5,
    ]) {
        DashboardMoreInfoNumberView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
