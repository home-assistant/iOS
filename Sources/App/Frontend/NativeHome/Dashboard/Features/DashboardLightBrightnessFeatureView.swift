import Shared
import SwiftUI

/// A light's brightness slider: the app's side of the frontend's
/// `hui-light-brightness-card-feature`.
struct DashboardLightBrightnessFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var control = DashboardControlValue()

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        let state = entity.entity
        // Brightness is 0 to 255 on the wire and a percentage on the slider. A light that is off
        // has none, and reads as zero.
        let brightness = state?.state == "on"
            ? ((state?.attributes.dictionary["brightness"] as? NSNumber)?.doubleValue)
            .map { ($0 / 255 * 100).rounded() }
            : nil
        HAControlSlider(
            value: Binding(
                get: { control.value },
                set: { newValue in
                    control.set(newValue) { value in
                        context.callService(
                            domain: "light",
                            service: "turn_on",
                            entityId: entity.entityId,
                            data: ["brightness_pct": .number(value)]
                        )
                    }
                }
            ),
            scale: HASliderScale(min: 1, max: 100, step: 1),
            // The grip shows on a light that is on, and the track is the light's own colour,
            // faint, as in the frontend's feature.
            showsHandle: state?.state == "on",
            isDisabled: state == nil || state?.state == "unavailable",
            label: HADesignSystemEnvironment.current.strings.lightBrightness,
            tint: context.presenter.color(entity: state),
            trackColor: context.presenter.color(entity: state),
            thickness: DashboardCardFeaturesView.height
        )
        .onAppear { control.sync(brightness ?? 0) }
        .onChange(of: brightness) { control.sync($0 ?? 0) }
    }
}

#Preview {
    DashboardLightBrightnessFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
