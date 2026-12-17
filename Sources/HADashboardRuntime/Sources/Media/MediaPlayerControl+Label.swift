public extension MediaPlayerControl {
    /// What the button does, in words, for assistive technologies.
    func label(_ strings: DashboardStrings) -> String {
        switch self {
        case .turnOn: strings.mediaTurnOn
        case .turnOff: strings.mediaTurnOff
        case .shuffle: strings.mediaShuffle
        case .previousTrack: strings.mediaPreviousTrack
        case .play: strings.mediaPlay
        case .pause: strings.mediaPause
        case .stop: strings.mediaStop
        case .nextTrack: strings.mediaNextTrack
        case .repeat: strings.mediaRepeat
        }
    }
}
