import SwiftUI

/// A light's hue and saturation sliders: the app's side of the frontend's
/// `hui-light-color-card-feature`.
///
/// The feature shows the hue, the saturation or both, as its `controls` option asks. With both,
/// one is a slider and the other a small square showing its colours, which a tap makes the slider.
struct DashboardLightColorFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature
    @StateObject private var hue = DashboardControlValue()
    @StateObject private var saturation = DashboardControlValue()
    /// Whether the saturation is the slider rather than the hue, when the feature shows both.
    @State private var isSaturationExpanded = false

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    /// The colours of every hue, from red round to red again: the frontend's `HUE_GRADIENT`.
    private static let hueGradient = Gradient(colors: stride(from: 0.0, through: 360, by: 60).map {
        Color(hue: $0 / 360, saturation: 1, brightness: 1)
    })

    var body: some View {
        if let state = entity.entity, LightColorRules.supportsColor(state) {
            let shows = LightColorRules.shows(feature.lightColorControl)
            let isSingle = !(shows.hue && shows.saturation)
            let hsColor = LightColorRules.hsColor(state)
            let isDisabled = state.state == Domain.State.unavailable.rawValue
            let isInactive = !isDisabled && !context.presenter.isActive(state)
            // The saturation runs from white to the light's hue at its fullest.
            let saturationGradient = Gradient(colors: [
                hsColor == nil ? .white : Color(hue: hue.value / 360, saturation: 0, brightness: 1),
                hsColor == nil
                    ? Color(white: 0.5)
                    : Color(hue: hue.value / 360, saturation: 1, brightness: 1),
            ])
            let turnOn: ([String: HADashboardValue]) -> Void = { data in
                context.callService(domain: .light, service: .turnOn, entityId: state.entityId, data: data)
            }
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                if shows.hue {
                    if isSingle || !isSaturationExpanded {
                        HAControlSlider(
                            value: Binding(
                                get: { hue.value },
                                set: { newValue in
                                    hue.set(newValue) { value in
                                        if let entity = entity.entity {
                                            turnOn(LightColorRules.data(hue: value, of: entity))
                                        }
                                    }
                                }
                            ),
                            scale: HASliderScale(min: 0, max: 360, step: 1),
                            mode: .cursor,
                            isDisabled: isDisabled,
                            label: context.strings.lightHue,
                            trackGradient: Self.hueGradient,
                            thickness: DashboardCardFeaturesView.height
                        )
                    } else {
                        HAControlGradientButton(
                            gradient: Self.hueGradient,
                            label: context.strings.lightHue,
                            isDisabled: isDisabled,
                            size: DashboardCardFeaturesView.height
                        ) {
                            isSaturationExpanded = false
                        }
                    }
                }
                if shows.saturation {
                    if isSingle || isSaturationExpanded {
                        HAControlSlider(
                            value: Binding(
                                get: { saturation.value },
                                set: { newValue in
                                    saturation.set(newValue) { value in
                                        if let entity = entity.entity {
                                            turnOn(LightColorRules.data(saturation: value, of: entity))
                                        }
                                    }
                                }
                            ),
                            scale: HASliderScale(min: 0, max: 100, step: 1),
                            mode: .cursor,
                            isDisabled: isDisabled,
                            label: context.strings.lightSaturation,
                            trackGradient: saturationGradient,
                            thickness: DashboardCardFeaturesView.height
                        )
                    } else {
                        HAControlGradientButton(
                            gradient: saturationGradient,
                            label: context.strings.lightSaturation,
                            isDisabled: isDisabled,
                            size: DashboardCardFeaturesView.height
                        ) {
                            isSaturationExpanded = true
                        }
                    }
                }
            }
            // A light that is off shows its colours faded, as the frontend does.
            .saturation(isInactive ? 0.5 : 1)
            .opacity(isInactive ? 0.4 : 1)
            .animation(.easeInOut(duration: 0.2), value: isSaturationExpanded)
            .onAppear {
                hue.sync(hsColor?.hue ?? 0)
                saturation.sync(hsColor?.saturation ?? 0)
            }
            .onChange(of: hsColor?.hue) { hue.sync($0 ?? 0) }
            .onChange(of: hsColor?.saturation) { saturation.sync($0 ?? 0) }
        }
    }
}

#Preview {
    VStack {
        DashboardLightColorFeatureView(
            feature: HADashboardCardFeature(type: "light-color"),
            entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
