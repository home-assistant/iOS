/// One button of a `media-player-playback` feature as the player is now: what it looks like,
/// whether it can be used, and the action a tap performs.
public struct MediaPlayerPlaybackButton: Equatable {
    public let control: MediaPlayerPlaybackControl
    public let icon: MaterialDesignIcons
    public let service: Service
    /// What the action is sent with besides the player: the next shuffle or repeat, the mute.
    public let data: [String: HADashboardValue]
    public let isDisabled: Bool

    public init(
        control: MediaPlayerPlaybackControl,
        icon: MaterialDesignIcons,
        service: Service,
        data: [String: HADashboardValue] = [:],
        isDisabled: Bool
    ) {
        self.control = control
        self.icon = icon
        self.service = service
        self.data = data
        self.isDisabled = isDisabled
    }

    public static func == (lhs: MediaPlayerPlaybackButton, rhs: MediaPlayerPlaybackButton) -> Bool {
        lhs.control == rhs.control && lhs.icon.name == rhs.icon.name && lhs.service == rhs.service
            && lhs.data == rhs.data && lhs.isDisabled == rhs.isDisabled
    }
}
