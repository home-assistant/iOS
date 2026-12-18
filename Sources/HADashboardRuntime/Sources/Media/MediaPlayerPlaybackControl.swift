/// A button a `media-player-playback` feature can show, by the name its `controls` option gives
/// it: the frontend's `MediaPlayerPlaybackControl`.
public enum MediaPlayerPlaybackControl: String, CaseIterable, Sendable {
    case turnOn = "turn_on"
    case turnOff = "turn_off"
    /// On or off, whichever the player is not.
    case power
    case play = "media_play"
    case pause = "media_pause"
    /// Play or pause, whichever the player is not doing.
    case playPause = "media_play_pause"
    case stop = "media_stop"
    case previousTrack = "media_previous_track"
    case nextTrack = "media_next_track"
    case volumeDown = "volume_down"
    case volumeUp = "volume_up"
    case volumeMute = "volume_mute"
    case shuffle
    case `repeat`

    /// The row a player shows when the feature names no controls. A player that only assumes its
    /// state cannot tell on from off or playing from paused, so it gets a button for each.
    public static func defaults(isAssumed: Bool) -> [MediaPlayerPlaybackControl] {
        isAssumed
            ? [.turnOn, .turnOff, .previousTrack, .play, .pause, .nextTrack]
            : [.power, .previousTrack, .playPause, .nextTrack]
    }

    /// The player's features that make the button worth showing: any one of them is enough.
    var features: [MediaPlayerFeature] {
        switch self {
        case .turnOn: [.turnOn]
        case .turnOff: [.turnOff]
        case .power: [.turnOn, .turnOff]
        case .play: [.play]
        case .pause: [.pause]
        case .playPause: [.play, .pause]
        case .stop: [.stop]
        case .previousTrack: [.previousTrack]
        case .nextTrack: [.nextTrack]
        case .volumeDown, .volumeUp: [.volumeStep]
        case .volumeMute: [.volumeMute]
        case .shuffle: [.shuffleSet]
        case .repeat: [.repeatSet]
        }
    }
}
