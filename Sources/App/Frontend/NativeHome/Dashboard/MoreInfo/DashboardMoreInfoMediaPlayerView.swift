import HAKit
import Shared
import SwiftUI

/// The details of a media player: what is playing, its transport, volume and source. The app's
/// side of the frontend's `more-info-media_player`.
struct DashboardMoreInfoMediaPlayerView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var volume = DashboardControlValue()
    @State private var artwork: UIImage?

    let entity: HAEntity
    let now: Date

    /// The bits of `MediaPlayerEntityFeature` the dialog depends on.
    private enum Feature {
        static let pause = 1
        static let seek = 2
        static let volumeSet = 4
        static let volumeMute = 8
        static let previousTrack = 16
        static let nextTrack = 32
        static let turnOn = 128
        static let turnOff = 256
        static let volumeStep = 1024
        static let selectSource = 2048
        static let stop = 4096
        static let play = 16384
        static let shuffleSet = 32768
        static let repeatSet = 262_144
    }

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let isPlaying = entity.state == "playing"
        let isOff = ["off", "unavailable", "unknown"].contains(entity.state)
        let picture = attributes.string("entity_picture")
        let level = attributes.number("volume_level") ?? 0
        let sources = attributes.strings("source_list")
        let call: (String, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: "media_player", service: service, entityId: entity.entityId, data: data)
        }
        let command: (Int, String) -> (() -> Void)? = { feature, service in
            !isOff && attributes.supports(feature) ? { call(service, [:]) } : nil
        }
        HAMoreInfoMediaPlayer(
            state: context.presenter.stateText(entity),
            artwork: artwork.map(Image.init(uiImage:)),
            isPlaying: isPlaying,
            title: attributes.string("media_title"),
            artist: attributes.string("media_artist") ?? attributes.string("media_series_title"),
            position: Binding(
                get: { Self.position(of: entity, attributes: attributes, at: now) },
                set: { call("media_seek", ["seek_position": .number($0)]) }
            ),
            duration: isOff ? nil : attributes.number("media_duration"),
            canSeek: attributes.supports(Feature.seek),
            onPlayPause: isOff || !(attributes.supports(Feature.play) || attributes.supports(Feature.pause))
                ? nil : { call("media_play_pause", [:]) },
            onStop: command(Feature.stop, "media_stop"),
            onPrevious: command(Feature.previousTrack, "media_previous_track"),
            onNext: command(Feature.nextTrack, "media_next_track"),
            shuffle: !isOff && attributes.supports(Feature.shuffleSet) ? Binding(
                get: { attributes.bool("shuffle") == true },
                set: { call("shuffle_set", ["shuffle": .bool($0)]) }
            ) : nil,
            repeatMode: !isOff && attributes.supports(Feature.repeatSet) ? Binding(
                get: { HAMoreInfoMediaPlayer.RepeatMode(rawValue: attributes.string("repeat") ?? "") ?? .off },
                set: { call("repeat_set", ["repeat": .string($0.rawValue)]) }
            ) : nil,
            volume: !isOff && attributes.supports(Feature.volumeSet) ? Binding(
                get: { volume.value },
                set: { newValue in
                    volume.set(newValue) { call("volume_set", ["volume_level": .number($0)]) }
                }
            ) : nil,
            isMuted: !isOff && attributes.supports(Feature.volumeMute) ? Binding(
                get: { attributes.bool("is_volume_muted") == true },
                set: { call("volume_mute", ["is_volume_muted": .bool($0)]) }
            ) : nil,
            onVolumeDown: command(Feature.volumeStep, "volume_down"),
            onVolumeUp: command(Feature.volumeStep, "volume_up"),
            commands: [
                isOff && attributes.supports(Feature.turnOn) ? HAMoreInfoCommand(
                    id: "turn_on",
                    icon: .powerIcon,
                    label: HADesignSystemEnvironment.current.strings.turnOn,
                    isDisabled: entity.state == "unavailable"
                ) { call("turn_on", [:]) } : nil,
                !isOff && attributes.supports(Feature.turnOff) ? HAMoreInfoCommand(
                    id: "turn_off",
                    icon: .powerIcon,
                    label: HADesignSystemEnvironment.current.strings.turnOff
                ) { call("turn_off", [:]) } : nil,
            ].compactMap { $0 },
            selects: !isOff && attributes.supports(Feature.selectSource) && !sources.isEmpty ? [
                HAMoreInfoSelect(
                    id: "source",
                    label: L10n.NativeHome.MoreInfo.source,
                    icon: .loginVariantIcon,
                    options: sources.map { HAControlSelectOption(id: $0, label: $0) },
                    selection: Binding(
                        get: { attributes.string("source") },
                        set: { source in
                            if let source {
                                call("select_source", ["source": .string(source)])
                            }
                        }
                    )
                ),
            ] : [],
            isUnavailable: entity.state == "unavailable"
        )
        .onAppear { volume.sync(level) }
        .onChange(of: level) { volume.sync($0) }
        .task(id: picture) {
            guard let picture else {
                artwork = nil
                return
            }
            artwork = await context.loadImage(.serverPath(picture))
        }
    }

    /// Where playback is: the position the server last reported, moved on by the time since when
    /// the player is playing.
    private static func position(of entity: HAEntity, attributes: DashboardEntityAttributes, at now: Date) -> Double {
        guard let position = attributes.number("media_position") else {
            return 0
        }
        guard entity.state == "playing", let updatedAt = attributes.date("media_position_updated_at") else {
            return position
        }
        let elapsed = max(now.timeIntervalSince(updatedAt), 0)
        return min(position + elapsed, attributes.number("media_duration") ?? .greatestFiniteMagnitude)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("media_player.speaker") {
        DashboardMoreInfoMediaPlayerView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
