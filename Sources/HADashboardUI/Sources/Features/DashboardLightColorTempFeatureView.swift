import SwiftUI

/// A light's colour temperature slider, painted from warm to cool: the app's side of the
/// frontend's `hui-light-color-temp-card-feature`.
struct DashboardLightColorTempFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var control = DashboardControlValue()

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, LightColorRules.supportsColorTemperature(state) {
            let range = LightColorRules.kelvinRange(state)
            let kelvin = LightColorRules.kelvin(state)
            HAControlSlider(
                value: Binding(
                    get: { control.value },
                    set: { newValue in
                        control.set(newValue) { value in
                            context.callService(
                                domain: .light,
                                service: .turnOn,
                                entityId: state.entityId,
                                data: LightColorRules.data(kelvin: value)
                            )
                        }
                    }
                ),
                scale: HASliderScale(min: range.lowerBound, max: range.upperBound, step: 1),
                mode: .cursor,
                showsHandle: context.presenter.isActive(state),
                isDisabled: state.state == Domain.State.unavailable.rawValue,
                label: context.strings.lightColorTemperature,
                trackGradient: HAColorTemperature.gradient(minKelvin: range.lowerBound, maxKelvin: range.upperBound),
                thickness: DashboardCardFeaturesView.height
            )
            .onAppear { control.sync(kelvin ?? range.lowerBound) }
            .onChange(of: kelvin) { control.sync($0 ?? range.lowerBound) }
        }
    }
}

#Preview {
    DashboardLightColorTempFeatureView(entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
