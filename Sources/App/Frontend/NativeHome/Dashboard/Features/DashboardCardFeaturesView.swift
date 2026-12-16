import Shared
import SwiftUI

/// The controls under a tile: the app's side of the frontend's `hui-card-features`.
///
/// A feature the app has no native control for yet draws nothing.
struct DashboardCardFeaturesView: View {
    let features: [LovelaceCardFeature]
    let entity: DashboardEntityObservable

    var body: some View {
        ForEach(features) { feature in
            switch feature.kind {
            case .lightBrightness:
                DashboardLightBrightnessFeatureView(entity: entity)
            case .coverOpenClose:
                DashboardCoverOpenCloseFeatureView(entity: entity)
            case .targetTemperature:
                DashboardTargetTemperatureFeatureView(entity: entity)
            case .fanSpeed:
                DashboardFanSpeedFeatureView(entity: entity)
            case .alarmModes:
                DashboardAlarmModesFeatureView(entity: entity)
            case .lockCommands:
                DashboardLockCommandsFeatureView(entity: entity)
            case .toggle:
                DashboardToggleFeatureView(entity: entity)
            case .trendGraph:
                DashboardTrendGraphFeatureView(entity: entity)
            case .unsupported:
                EmptyView()
            }
        }
    }
}

#Preview {
    VStack {
        DashboardCardFeaturesView(
            features: [LovelaceCardFeature(type: "light-brightness")],
            entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
        DashboardCardFeaturesView(
            features: [LovelaceCardFeature(type: "cover-open-close")],
            entity: DashboardPreviewFixtures.context.states.observable(for: "cover.blinds")
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
