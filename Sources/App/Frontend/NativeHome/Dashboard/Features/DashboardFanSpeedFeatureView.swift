import Shared
import SwiftUI

/// A fan's speed slider: the app's side of the frontend's `hui-fan-speed-card-feature`.
struct DashboardFanSpeedFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var control = DashboardControlValue()

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        // A fan that is off reads as zero whatever speed it remembers.
        let percentage = state?.state == "on" ? (attributes["percentage"] as? NSNumber)?.doubleValue ?? 0 : 0
        let step = (attributes["percentage_step"] as? NSNumber)?.doubleValue ?? 1
        HAControlSlider(
            value: Binding(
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
            scale: HASliderScale(min: 0, max: 100, step: max(step, 1)),
            showsHandle: state?.state == "on",
            isDisabled: state == nil || state?.state == "unavailable",
            tint: context.presenter.color(entity: state),
            trackColor: context.presenter.color(entity: state)
        )
        .onAppear { control.sync(percentage) }
        .onChange(of: percentage) { control.sync($0) }
    }
}

#Preview {
    DashboardFanSpeedFeatureView(entity: DashboardPreviewFixtures.context.states.observable(for: "fan.ceiling"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
