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
        // A fan that is not running reads as zero whatever speed it remembers.
        let isActive = state.map { EntityStateActivity.isActive(entityId: $0.entityId, state: $0.state) } ?? false
        let percentage = isActive ? (attributes["percentage"] as? NSNumber)?.doubleValue ?? 0 : 0
        let step = (attributes["percentage_step"] as? NSNumber)?.doubleValue
        Group {
            // A fan with a few speeds gets a button for each, as in the frontend; one with more
            // gets a slider. Off counts as one of them.
            if let state, FanSpeeds.showsButtons(step: step) {
                HAControlSelect(
                    options: FanSpeeds.options(step: step, entity: state, context: context),
                    selection: Binding(
                        get: { FanSpeeds.speed(forPercentage: percentage, step: step).id },
                        set: { selected in
                            guard let speed = selected.flatMap(FanSpeed.init(id:)) else {
                                return
                            }
                            context.callService(
                                domain: .fan,
                                service: .setPercentage,
                                entityId: entity.entityId,
                                data: ["percentage": .number(FanSpeeds.percentage(for: speed, step: step))]
                            )
                        }
                    ),
                    hidesOptionLabels: true,
                    isDisabled: state.state == Domain.State.unavailable.rawValue,
                    tint: context.presenter.color(entity: state),
                    thickness: DashboardCardFeaturesView.height,
                    padding: .zero
                )
            } else {
                HAControlSlider(
                    value: Binding(
                        get: { control.value },
                        set: { newValue in
                            control.set(newValue) { value in
                                context.callService(
                                    domain: .fan,
                                    service: .setPercentage,
                                    entityId: entity.entityId,
                                    data: ["percentage": .number(value)]
                                )
                            }
                        }
                    ),
                    scale: HASliderScale(min: 0, max: 100, step: max(step ?? 1, 1)),
                    showsHandle: isActive,
                    isDisabled: state == nil || state?.state == Domain.State.unavailable.rawValue,
                    tint: context.presenter.color(entity: state),
                    trackColor: context.presenter.color(entity: state),
                    thickness: DashboardCardFeaturesView.height
                )
            }
        }
        .onAppear { control.sync(percentage) }
        .onChange(of: percentage) { control.sync($0) }
    }
}

#Preview {
    DashboardFanSpeedFeatureView(entity: DashboardPreviewFixtures.context.states.observable(for: "fan.ceiling"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
