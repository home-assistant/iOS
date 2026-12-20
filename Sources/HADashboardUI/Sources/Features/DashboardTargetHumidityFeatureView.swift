import SwiftUI

/// A humidifier's target humidity slider: the app's side of the frontend's
/// `hui-target-humidity-card-feature`.
struct DashboardTargetHumidityFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var control = DashboardControlValue()

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, let target = HumidifierTargetHumidity(state) {
            HAControlSlider(
                value: Binding(
                    get: { control.value },
                    set: { newValue in
                        control.set(newValue) { value in
                            context.callService(
                                domain: .humidifier,
                                service: .setHumidity,
                                entityId: state.entityId,
                                data: HumidifierTargetHumidity.data(value)
                            )
                        }
                    }
                ),
                scale: HASliderScale(min: target.min, max: target.max, step: HumidifierTargetHumidity.step),
                isDisabled: state.state == Domain.State.unavailable.rawValue,
                label: context.presenter.attributeName("humidity", of: state),
                tint: context.presenter.color(entity: state),
                trackColor: context.presenter.color(entity: state),
                thickness: DashboardCardFeaturesView.height
            )
            .onAppear { control.sync(target.value ?? target.min) }
            .onChange(of: target.value) { control.sync($0 ?? target.min) }
        }
    }
}

#Preview {
    DashboardTargetHumidityFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "humidifier.bedroom")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
