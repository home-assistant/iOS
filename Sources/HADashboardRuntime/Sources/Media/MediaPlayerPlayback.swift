import HAKit

/// The buttons of a `media-player-playback` feature: the frontend's
/// `computeMediaPlayerPlaybackButtons`.
///
/// A control the player has no feature for is left out. One that does not apply in the state the
/// player is in is kept and disabled, or left out too when the feature hides disabled controls.
/// On a narrow card, a row of more than three loses its track buttons.
public enum MediaPlayerPlayback {
    /// The width under which a card is narrow, in points.
    public static let narrowWidth: Double = 200

    public static func buttons(
        of entity: HAEntity,
        controls: [String]?,
        hidesDisabledControls: Bool = false,
        isNarrow: Bool = false
    ) -> [MediaPlayerPlaybackButton] {
        let attributes = DashboardEntityAttributes(entity)
        let features = attributes.supportedFeatures
        let isAssumed = attributes.bool("assumed_state") == true
        let wanted = controls.map { $0.compactMap(MediaPlayerPlaybackControl.init(rawValue:)) }
            ?? MediaPlayerPlaybackControl.defaults(isAssumed: isAssumed)
        var buttons = wanted
            .filter { control in control.features.contains { $0.isSupported(by: features) } }
            .map { button($0, entity: entity, attributes: attributes, isAssumed: isAssumed) }
        if hidesDisabledControls {
            buttons.removeAll(where: \.isDisabled)
        }
        if isNarrow, buttons.count > 3 {
            buttons.removeAll { $0.control == .previousTrack || $0.control == .nextTrack }
        }
        return buttons
    }

    // swiftlint:disable:next function_body_length
    private static func button(
        _ control: MediaPlayerPlaybackControl,
        entity: HAEntity,
        attributes: DashboardEntityAttributes,
        isAssumed: Bool
    ) -> MediaPlayerPlaybackButton {
        let isActive = EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state)
        let isPlaying = entity.state == MediaPlayerState.playing.rawValue
        let isUnavailable = entity.state == MediaPlayerState.unavailable.rawValue
        // Track controls only make sense while there is something to play.
        let hasMedia = isPlaying || entity.state == MediaPlayerState.paused.rawValue || isAssumed
        let features = attributes.supportedFeatures
        func make(
            _ icon: MaterialDesignIcons,
            _ service: Service,
            _ data: [String: HADashboardValue] = [:],
            disabled: Bool
        ) -> MediaPlayerPlaybackButton {
            MediaPlayerPlaybackButton(control: control, icon: icon, service: service, data: data, isDisabled: disabled)
        }
        switch control {
        case .turnOn:
            return make(.powerOnIcon, .turnOn, disabled: isUnavailable || (isActive && !isAssumed))
        case .turnOff:
            return make(.powerOffIcon, .turnOff, disabled: !isActive && !isAssumed)
        case .power:
            let feature: MediaPlayerFeature = isActive ? .turnOff : .turnOn
            return make(
                .powerStandbyIcon,
                isActive ? .turnOff : .turnOn,
                disabled: isUnavailable || !feature.isSupported(by: features)
            )
        case .play:
            return make(.playIcon, .mediaPlay, disabled: !isAssumed && (!isActive || isPlaying))
        case .pause:
            return make(.pauseIcon, .mediaPause, disabled: !isPlaying && !isAssumed)
        case .playPause:
            let canPause = MediaPlayerFeature.pause.isSupported(by: features)
            if !isPlaying {
                return make(.playIcon, .mediaPlay, disabled: !isActive)
            }
            return canPause
                ? make(.pauseIcon, .mediaPause, disabled: !isActive)
                : make(.stopIcon, .mediaStop, disabled: !isActive)
        case .stop:
            return make(.stopIcon, .mediaStop, disabled: !hasMedia)
        case .previousTrack:
            return make(.skipPreviousIcon, .mediaPreviousTrack, disabled: !hasMedia)
        case .nextTrack:
            return make(.skipNextIcon, .mediaNextTrack, disabled: !hasMedia)
        case .volumeDown:
            return make(.volumeMinusIcon, .volumeDown, disabled: !isActive)
        case .volumeUp:
            return make(.volumePlusIcon, .volumeUp, disabled: !isActive)
        case .volumeMute:
            let isMuted = attributes.bool("is_volume_muted") == true
            return make(
                isMuted ? .volumeOffIcon : .volumeHighIcon,
                .volumeMute,
                ["is_volume_muted": .bool(!isMuted)],
                disabled: !isActive
            )
        case .shuffle:
            let isShuffling = attributes.bool("shuffle") == true
            return make(
                isShuffling ? .shuffleIcon : .shuffleDisabledIcon,
                .shuffleSet,
                ["shuffle": .bool(!isShuffling)],
                disabled: !hasMedia
            )
        case .repeat:
            let mode = attributes.string("repeat").flatMap(MediaRepeatMode.init(rawValue:)) ?? .off
            // The feature goes off, one, all: the other way round from the player's details.
            let next: MediaRepeatMode = switch mode {
            case .off: .one
            case .one: .all
            case .all: .off
            }
            let icon: MaterialDesignIcons = switch mode {
            case .all: .repeatIcon
            case .one: .repeatOnceIcon
            case .off: .repeatOffIcon
            }
            return make(icon, .repeatSet, ["repeat": .string(next.rawValue)], disabled: !hasMedia)
        }
    }
}
