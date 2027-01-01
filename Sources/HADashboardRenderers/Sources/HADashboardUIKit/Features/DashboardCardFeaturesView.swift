import SwiftUI

/// The controls under a tile: the app's side of the frontend's `hui-card-features`.
///
/// A feature the app has no native control for yet is drawn as a note that names it, in the
/// room the control would take.
struct DashboardCardFeaturesView: View {
    @Environment(\.haRadii) private var radii
    let features: [HADashboardCardFeature]
    let entity: DashboardEntityObservable
    /// How many features share a row: one, or two under a tile whose first feature is beside its
    /// name.
    var columns = 1
    /// The area of an area card, for the features that work a whole area.
    var areaId: String?
    /// The entities that area card leaves out.
    var excludedEntities: [String]?

    /// `--feature-height`: how tall one feature is on a card.
    static let height: CGFloat = 42
    /// `--feature-border-radius`, which every control of a feature takes: the theme's
    /// `--ha-border-radius-lg`, this without one.
    static let cornerRadius: CGFloat = 12

    var body: some View {
        let drawn = features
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
                    case .mediaPlayerPlayback:
                        DashboardMediaPlayerPlaybackFeatureView(feature: feature, entity: entity)
                    case .numericInput:
                        DashboardNumericInputFeatureView(feature: feature, entity: entity)
                    case .vacuumCommands:
                        DashboardCommandsFeatureView(entity: entity, domain: .vacuum) { state, strings in
                            FeatureCommands.vacuum(state, commands: feature.choices, strings: strings)
                        }
                    case .lawnMowerCommands:
                        DashboardCommandsFeatureView(entity: entity, domain: .lawnMower) { state, strings in
                            FeatureCommands.lawnMower(state, commands: feature.choices, strings: strings)
                        }
                    case .counterActions:
                        DashboardCommandsFeatureView(entity: entity, domain: .counter) { state, strings in
                            FeatureCommands.counter(state, actions: feature.choices, strings: strings)
                        }
                    // Covers, valves and actions
                    case .coverPosition, .coverTiltPosition, .valvePosition:
                        if let slider = PositionSliderFeature(kind: feature.kind) {
                            DashboardPositionSliderFeatureView(slider: slider, entity: entity)
                        }
                    case .coverPositionFavorite, .coverTiltFavorite, .valvePositionFavorite:
                        if let favorites = FavoritePositionsFeature(kind: feature.kind) {
                            DashboardFavoritePositionsFeatureView(favorites: favorites, entity: entity)
                        }
                    case .coverTilt:
                        DashboardCommandsFeatureView(entity: entity, domain: .cover) { state, strings in
                            FeatureCommands.coverTilt(state, strings: strings)
                        }
                    case .valveOpenClose:
                        DashboardValveOpenCloseFeatureView(entity: entity)
                    case .lockOpenDoor:
                        DashboardLockOpenDoorFeatureView(entity: entity)
                    case .button:
                        DashboardButtonFeatureView(feature: feature, entity: entity)
                    case .updateActions:
                        DashboardUpdateActionsFeatureView(feature: feature, entity: entity)
                    case .dateSet:
                        DashboardDateSetFeatureView(entity: entity)
                    // Lights, media, climate and more
                    case .lightColorTemp:
                        DashboardLightColorTempFeatureView(entity: entity)
                    case .lightColor:
                        DashboardLightColorFeatureView(feature: feature, entity: entity)
                    case .lightColorFavorites:
                        DashboardLightColorFavoritesFeatureView(entity: entity)
                    case .mediaPlayerVolumeSlider, .mediaPlayerVolumeButtons:
                        DashboardMediaPlayerVolumeFeatureView(feature: feature, entity: entity)
                    case .fanOscillate:
                        DashboardFanOscillateFeatureView(entity: entity)
                    case .targetHumidity:
                        DashboardTargetHumidityFeatureView(entity: entity)
                    case .humidifierToggle:
                        DashboardHumidifierToggleFeatureView(entity: entity)
                    case .timerActions:
                        DashboardCommandsFeatureView(entity: entity, domain: .timer) { state, strings in
                            FeatureCommands.timer(state, actions: feature.choices, strings: strings)
                        }
                    case .timerPresets:
                        DashboardTimerPresetsFeatureView(feature: feature, entity: entity)
                    case .temperatureForecast, .precipitationForecast:
                        DashboardForecastFeatureView(feature: feature, entity: entity)
                    case .areaControls:
                        if let areaId {
                            DashboardAreaControlsFeatureView(
                                feature: feature,
                                areaId: areaId,
                                excludedEntities: excludedEntities
                            )
                        }
                    case .barGauge:
                        DashboardBarGaugeFeatureView(feature: feature, entity: entity)
                    default:
                        if let mode = ModeSelectFeature(kind: feature.kind) {
                            DashboardModeSelectFeatureView(feature: feature, mode: mode, entity: entity)
                        } else {
                            // Read by the parser and with no native control yet, or a custom
                            // feature: said in place.
                            DashboardUnsupportedFeatureView(type: feature.raw["type"]?.stringValue ?? "")
                        }
                    }
                }
            }
            .environment(\.haControlCornerRadius, radii(Self.cornerRadius))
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
