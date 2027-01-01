import SwiftUI

/// A sensor's value as a bar filled between the feature's ends, in the colour of the segment it
/// has reached: the app's side of the frontend's `hui-bar-gauge-card-feature`.
struct DashboardBarGaugeFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, BarGauge.supports(state),
           let gauge = BarGauge(state, min: feature.min, max: feature.max, segments: feature.segments) {
            // The tile's colour unless a segment gives one.
            let color = DashboardColor.color(named: gauge.colorName) ?? context.presenter.color(entity: state)
            HABar(
                value: gauge.fraction * 100,
                tint: color,
                track: color.opacity(0.2),
                thickness: DashboardCardFeaturesView.height,
                cornerRadius: DashboardCardFeaturesView.cornerRadius
            )
            .animation(.easeInOut(duration: 0.18), value: gauge.fraction)
            .allowsHitTesting(false)
        }
    }
}

#Preview {
    DashboardBarGaugeFeatureView(
        feature: HADashboardCardFeature(type: "bar-gauge"),
        entity: DashboardPreviewFixtures.context.states.observable(for: "sensor.living_room_humidity")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
