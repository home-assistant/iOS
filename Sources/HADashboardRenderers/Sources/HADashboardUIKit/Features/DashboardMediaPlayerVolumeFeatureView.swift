import SwiftUI

/// A player's volume, as a slider or as minus and plus buttons, with a mute button beside it: the
/// app's side of the frontend's `hui-media-player-volume-slider-card-feature` and
/// `hui-media-player-volume-buttons-card-feature`.
struct DashboardMediaPlayerVolumeFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature
    @StateObject private var control = DashboardControlValue()
    /// The buttons' presses add up before they are sent, as the target temperature's do.
    @StateObject private var steps = DashboardControlValue(delay: .seconds(1))

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, MediaPlayerVolume.supports(state) {
            let isDisabled = state.state == Domain.State.unavailable.rawValue
            let volume = MediaPlayerVolume.percentage(of: state)
            let isMuted = MediaPlayerVolume.isMuted(state)
            let setVolume: (Double) -> Void = { value in
                context.callService(
                    domain: .mediaPlayer,
                    service: .volumeSet,
                    entityId: state.entityId,
                    data: MediaPlayerVolume.data(percentage: value)
                )
            }
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                if feature.kind == .mediaPlayerVolumeButtons {
                    HAControlNumberButtons(
                        value: Binding(
                            get: { steps.value },
                            set: { newValue in steps.set(newValue, commit: setVolume) }
                        ),
                        scale: HASliderScale(min: 0, max: 100, step: feature.step ?? MediaPlayerVolume.defaultStep),
                        unit: "%",
                        isDisabled: isDisabled,
                        label: context.strings.mediaVolume,
                        height: DashboardCardFeaturesView.height
                    )
                } else {
                    HAControlSlider(
                        value: Binding(
                            get: { control.value },
                            set: { newValue in control.set(newValue, commit: setVolume) }
                        ),
                        scale: HASliderScale(min: 0, max: 100, step: 1),
                        showsHandle: context.presenter.isActive(state),
                        isDisabled: isDisabled,
                        label: context.strings.mediaVolume,
                        tint: context.presenter.color(entity: state),
                        trackColor: context.presenter.color(entity: state),
                        thickness: DashboardCardFeaturesView.height
                    )
                }
                if MediaPlayerVolume.showsMuteButton(state, option: feature.showsMuteButton) {
                    HAControlButton(
                        icon: MediaPlayerVolume.muteIcon(isMuted: isMuted),
                        label: isMuted ? context.strings.mediaVolumeMuteOff : context.strings.mediaVolumeMuteOn,
                        isDisabled: isDisabled,
                        size: DashboardCardFeaturesView.height
                    ) {
                        context.callService(
                            domain: .mediaPlayer,
                            service: .volumeMute,
                            entityId: state.entityId,
                            data: MediaPlayerVolume.muteData(state)
                        )
                    }
                }
            }
            .onAppear {
                control.sync(volume ?? 0)
                steps.sync(volume ?? 0)
            }
            .onChange(of: volume) {
                control.sync($0 ?? 0)
                steps.sync($0 ?? 0)
            }
        }
    }
}

#Preview {
    VStack {
        DashboardMediaPlayerVolumeFeatureView(
            feature: HADashboardCardFeature(type: "media-player-volume-slider"),
            entity: DashboardPreviewFixtures.context.states.observable(for: "media_player.speaker")
        )
        DashboardMediaPlayerVolumeFeatureView(
            feature: HADashboardCardFeature(type: "media-player-volume-buttons"),
            entity: DashboardPreviewFixtures.context.states.observable(for: "media_player.speaker")
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
