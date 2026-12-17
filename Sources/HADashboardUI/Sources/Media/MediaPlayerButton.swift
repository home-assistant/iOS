/// One button a media player shows right now: what it does and how it looks while the player is
/// in the state it is in.
struct MediaPlayerButton: Equatable {
    let control: MediaPlayerControl
    let icon: MaterialDesignIcons

    static func == (lhs: MediaPlayerButton, rhs: MediaPlayerButton) -> Bool {
        lhs.control == rhs.control && lhs.icon.name == rhs.icon.name
    }
}
