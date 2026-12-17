/// What a media player can do, as the bits of its `supported_features`: the frontend's
/// `MediaPlayerEntityFeature`.
public enum MediaPlayerFeature: Int, CaseIterable {
    case pause = 1
    case seek = 2
    case volumeSet = 4
    case volumeMute = 8
    case previousTrack = 16
    case nextTrack = 32
    case turnOn = 128
    case turnOff = 256
    case playMedia = 512
    case volumeStep = 1024
    case selectSource = 2048
    case stop = 4096
    case clearPlaylist = 8192
    case play = 16384
    case shuffleSet = 32768
    case selectSoundMode = 65536
    case browseMedia = 131_072
    case repeatSet = 262_144
    case grouping = 524_288
    case mediaAnnounce = 1_048_576
    case mediaEnqueue = 2_097_152
    case searchMedia = 4_194_304

    /// Whether a player whose `supported_features` is `features` can do this.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
