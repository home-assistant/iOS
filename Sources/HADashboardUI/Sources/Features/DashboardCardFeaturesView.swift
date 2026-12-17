import SwiftUI

/// The controls under a tile: the app's side of the frontend's `hui-card-features`.
///
/// A feature the app has no native control for yet draws nothing.
struct DashboardCardFeaturesView: View {
    let features: [HADashboardCardFeature]
    let entity: DashboardEntityObservable
    /// How many features share a row: one, or two under a tile whose first feature is beside its
    /// name.
    var columns = 1

    /// `--feature-height`: how tall one feature is on a card.
    static let height: CGFloat = 42
    /// `--feature-border-radius`, which every control of a feature takes.
    static let cornerRadius: CGFloat = 12

    var body: some View {
        // Only the features there is something to draw for take room: a card whose features all
        // lack a native version is the card without them, not the card over an empty row.
        let drawn = features.filter { feature in
            if case .unknown = feature.kind {
                return false
            }
            return true
        }
        if !drawn.isEmpty {
            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(), spacing: DesignSystem.Spaces.oneAndHalf),
                    count: max(min(columns, drawn.count), 1)
                ),
                spacing: DesignSystem.Spaces.oneAndHalf
            ) {
                ForEach(drawn) { feature in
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
                    case .unknown:
                        EmptyView()
                    }
                }
            }
            .environment(\.haControlCornerRadius, Self.cornerRadius)
        }
    }
}

#Preview {
    VStack {
        DashboardCardFeaturesView(
            features: [HADashboardCardFeature(type: "light-brightness")],
            entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
        DashboardCardFeaturesView(
            features: [HADashboardCardFeature(type: "cover-open-close")],
            entity: DashboardPreviewFixtures.context.states.observable(for: "cover.blinds")
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
