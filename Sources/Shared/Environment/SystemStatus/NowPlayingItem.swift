#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation

/// What the Music app is playing. Other apps' playback is not visible to the app.
public struct NowPlayingItem: Equatable {
    /// `playing`, `paused`, `stopped`, `interrupted` or `seeking`.
    public var playbackState: String
    public var title: String?
    public var artist: String?
    public var album: String?
    /// Length of the item, in seconds.
    public var duration: TimeInterval?

    public init(
        playbackState: String,
        title: String? = nil,
        artist: String? = nil,
        album: String? = nil,
        duration: TimeInterval? = nil
    ) {
        self.playbackState = playbackState
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
    }
}
#endif
