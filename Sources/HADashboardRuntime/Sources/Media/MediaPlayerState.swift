/// The states of a media player its controls depend on.
public enum MediaPlayerState: String, CaseIterable {
    case playing
    case paused
    case idle
    case on
    case off
    case standby
    case buffering
    case unavailable
    case unknown
}
