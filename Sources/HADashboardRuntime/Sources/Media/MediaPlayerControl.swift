/// A button of a media player: what it does, by the name of the action it performs.
public enum MediaPlayerControl: String, CaseIterable {
    case turnOn = "turn_on"
    case turnOff = "turn_off"
    case shuffle = "shuffle_set"
    case previousTrack = "media_previous_track"
    case play = "media_play"
    case pause = "media_pause"
    case stop = "media_stop"
    case nextTrack = "media_next_track"
    case `repeat` = "repeat_set"

    public var service: Service {
        switch self {
        case .turnOn: .turnOn
        case .turnOff: .turnOff
        case .shuffle: .shuffleSet
        case .previousTrack: .mediaPreviousTrack
        case .play: .mediaPlay
        case .pause: .mediaPause
        case .stop: .mediaStop
        case .nextTrack: .mediaNextTrack
        case .repeat: .repeatSet
        }
    }

    /// The buttons that start and stop what is playing, which a card draws larger.
    public var isTransport: Bool {
        switch self {
        case .play, .pause, .stop: true
        default: false
        }
    }
}
