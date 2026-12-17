/// One button a media player shows right now: what it does and how it looks while the player is
/// in the state it is in.
public struct MediaPlayerButton: Equatable {
    public let control: MediaPlayerControl
    public let icon: MaterialDesignIcons

    public init(control: MediaPlayerControl, icon: MaterialDesignIcons) {
        self.control = control
        self.icon = icon
    }

    public static func == (lhs: MediaPlayerButton, rhs: MediaPlayerButton) -> Bool {
        lhs.control == rhs.control && lhs.icon.name == rhs.icon.name
    }
}
