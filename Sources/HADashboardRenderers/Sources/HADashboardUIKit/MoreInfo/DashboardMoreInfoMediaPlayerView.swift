import HAKit
import SwiftUI

/// The details of a media player: what is playing, its transport, volume and source. The app's
/// side of the frontend's `more-info-media_player`.
struct DashboardMoreInfoMediaPlayerView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var volume = DashboardControlValue()
    @State private var artwork: UIImage?
    @State private var isJoining = false

    let entity: HAEntity
    let now: Date

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let values = entity.attributes.dictionary
        let isUnavailable = entity.state == Domain.State.unavailable.rawValue
        let isActive = EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state)
        let supports: (MediaPlayerFeature) -> Bool = { $0.isSupported(by: attributes.supportedFeatures) }
        let picture = attributes.string("entity_picture_local") ?? attributes.string("entity_picture")
        let level = attributes.number("volume_level") ?? 0
        let call: (Service, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: .mediaPlayer, service: service, entityId: entity.entityId, data: data)
        }
        // `computeMediaControls`, with shuffle and repeat.
        let buttons = MediaPlayerPresentation.buttons(
            entityId: entity.entityId,
            state: entity.state,
            attributes: values,
            isExtended: true
        )
        let command: (MediaPlayerControl) -> HAMoreInfoCommand? = { control in
            buttons.first { $0.control == control }.map { button in
                HAMoreInfoCommand(id: control.rawValue, icon: button.icon, label: control.label(context.strings)) {
                    call(control.service, MediaPlayerPresentation.data(for: control, attributes: values))
                }
            }
        }
        let main = MediaPlayerPresentation.withoutSecondaryStop(buttons, attributes: values)
        let hasSecondaryStop = buttons.contains { $0.control == .stop } && !main.contains { $0.control == .stop }
        let sources = attributes.strings("source_list")
        let soundModes = attributes.strings("sound_mode_list")
        let select: (String, String, MaterialDesignIcons, [String], Service) -> HAMoreInfoMediaPlayer.RowItem = {
            attribute, label, icon, options, service in
            .select(HAMoreInfoSelect(
                id: attribute,
                label: label,
                icon: icon,
                options: options.map {
                    HAControlSelectOption(
                        id: $0,
                        label: context.presenter.attributeText(attribute, of: entity, value: $0)
                    )
                },
                selection: Binding(
                    get: { attributes.string(attribute) },
                    set: { option in
                        if let option, option != attributes.string(attribute) {
                            call(service, [attribute: .string(option)])
                        }
                    }
                )
            ))
        }
        let row: [HAMoreInfoMediaPlayer.RowItem?] = [
            hasSecondaryStop ? command(.stop).map { .command($0) } : nil,
            supports(.browseMedia)
                ? .command(HAMoreInfoCommand(
                    id: DashboardUnavailableFeature.mediaBrowser.rawValue,
                    icon: .playBoxMultipleIcon,
                    label: context.strings.mediaBrowse
                ) {
                    // The media browser's own page, on this player.
                    context.perform(.navigate(path: "/media-browser/\(entity.entityId)"))
                }) : nil,
            !isUnavailable && supports(.grouping)
                ? .command(HAMoreInfoCommand(
                    id: DashboardUnavailableFeature.mediaJoin.rawValue,
                    icon: .speakerMultipleIcon,
                    label: context.strings.mediaJoin
                ) {
                    isJoining = true
                }) : nil,
            supports(.selectSource) && !sources.isEmpty
                ? select("source", context.strings.source, .loginVariantIcon, sources, .selectSource) : nil,
            supports(.selectSoundMode) && !soundModes.isEmpty
                ? select(
                    "sound_mode",
                    context.strings.mediaSoundMode,
                    .musicNoteEighthIcon,
                    soundModes,
                    .selectSoundMode
                )
                : nil,
            command(.turnOn).map { .command($0) },
            command(.turnOff).map { .command($0) },
        ]
        // `_renderVolumeControl`: only for a player that is on, or cannot tell.
        let showsVolume = (supports(.volumeSet) || supports(.volumeStep))
            && (isActive || attributes.bool("assumed_state") == true)
        let steps = showsVolume && supports(.volumeStep) && !supports(.volumeSet)
        HAMoreInfoMediaPlayer(
            state: context.presenter.stateText(entity),
            artwork: artwork.map(Image.init(uiImage:)),
            isPlaying: MediaPlayerState(rawValue: entity.state) == .playing,
            title: MediaPlayerPresentation.title(attributes.string("media_title")),
            artist: Optional(MediaPlayerPresentation.description(attributes: values)).flatMap { $0.isEmpty ? nil : $0 },
            position: MediaPlayerPresentation.position(
                state: entity.state,
                attributes: values,
                updatedAt: attributes.date("media_position_updated_at"),
                now: now
            ).rounded(.down),
            duration: attributes.number("media_duration"),
            canSeek: isActive && supports(.seek),
            onSeek: { call(.mediaSeek, ["seek_position": .number($0)]) },
            leadingControls: [command(.repeat), command(.previousTrack)],
            mainControls: [MediaPlayerControl.pause, .play, .stop].compactMap { control in
                main.contains { $0.control == control } ? command(control) : nil
            },
            trailingControls: [command(.nextTrack), command(.shuffle)],
            volume: showsVolume && supports(.volumeSet) ? Binding(
                get: { volume.value },
                set: { newValue in
                    volume.set(newValue) { call(.volumeSet, ["volume_level": .number($0)]) }
                }
            ) : nil,
            isMuted: showsVolume && supports(.volumeMute) ? Binding(
                get: { attributes.bool("is_volume_muted") == true },
                set: { call(.volumeMute, ["is_volume_muted": .bool($0)]) }
            ) : nil,
            onVolumeDown: steps ? { call(.volumeDown, [:]) } : nil,
            onVolumeUp: steps ? { call(.volumeUp, [:]) } : nil,
            row: row.compactMap { $0 },
            isUnavailable: isUnavailable
        )
        .onAppear { volume.sync(level) }
        .onChange(of: level) { volume.sync($0) }
        .sheet(isPresented: $isJoining) {
            DashboardMediaPlayerJoinSheet(entityId: entity.entityId)
                .haSystemText()
                .environmentObject(context)
        }
        .task(id: picture) {
            guard let picture else {
                artwork = nil
                return
            }
            artwork = await context.loadImage(.serverPath(picture))
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("media_player.speaker") {
        DashboardMoreInfoMediaPlayerView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
