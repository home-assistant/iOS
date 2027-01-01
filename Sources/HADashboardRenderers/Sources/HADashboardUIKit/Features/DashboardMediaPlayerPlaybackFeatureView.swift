import SwiftUI

/// A player's playback buttons: the app's side of the frontend's
/// `hui-media-player-playback-card-feature`.
///
/// The row is the one the feature names, or the frontend's default. On a narrow card a row of
/// more than three loses its track buttons.
struct DashboardMediaPlayerPlaybackFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature
    @State private var width: CGFloat = .zero

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, state.domain == Domain.mediaPlayer.rawValue {
            let buttons = MediaPlayerPlayback.buttons(
                of: state,
                controls: feature.choices,
                hidesDisabledControls: feature.hidesDisabledControls == true,
                isNarrow: width > .zero && Double(width) < MediaPlayerPlayback.narrowWidth
            )
            HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                ForEach(buttons, id: \.control) { button in
                    HAControlButton(
                        icon: button.icon,
                        label: label(of: button.control),
                        isDisabled: button.isDisabled,
                        size: nil
                    ) {
                        context.callService(
                            domain: .mediaPlayer,
                            service: button.service,
                            entityId: state.entityId,
                            data: button.data
                        )
                    }
                }
            }
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        }
    }

    private func label(of control: MediaPlayerPlaybackControl) -> String {
        let strings = context.strings
        return switch control {
        case .turnOn: strings.mediaTurnOn
        case .turnOff: strings.mediaTurnOff
        case .power: context.presenter.isActive(entity.entity) ? strings.mediaTurnOff : strings.mediaTurnOn
        case .play: strings.mediaPlay
        case .pause: strings.mediaPause
        case .playPause: entity.entity?.state == MediaPlayerState.playing.rawValue
            ? strings.mediaPause
            : strings.mediaPlay
        case .stop: strings.mediaStop
        case .previousTrack: strings.mediaPreviousTrack
        case .nextTrack: strings.mediaNextTrack
        case .volumeDown: strings.mediaVolumeDown
        case .volumeUp: strings.mediaVolumeUp
        case .volumeMute: strings.mediaVolumeMute
        case .shuffle: strings.mediaShuffle
        case .repeat: strings.mediaRepeat
        }
    }
}

#Preview {
    DashboardMediaPlayerPlaybackFeatureView(
        feature: HADashboardCardFeature(type: "media-player-playback"),
        entity: DashboardPreviewFixtures.context.states.observable(for: "media_player.living_room")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
