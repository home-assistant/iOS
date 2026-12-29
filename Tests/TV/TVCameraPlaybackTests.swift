import AVFoundation
import Testing
@testable import TVApp

/// A camera's HLS stream that cannot be played ends, so that something else is shown.
@MainActor
struct TVCameraPlaybackTests {
    @Test(.timeLimit(.minutes(1)))
    func aStreamThatCannotBeLoadedIsOver() async throws {
        let item = try AVPlayerItem(url: #require(URL(string: "http://127.0.0.1:1/stream.m3u8")))
        let player = AVPlayer(playerItem: item)
        player.play()
        await TVCameraPlayback.follow(item, of: player)
        #expect(!Task.isCancelled)
    }

    @Test(.timeLimit(.minutes(1)))
    func oneThatIsNoLongerWatchedIsLeft() async throws {
        let item = try AVPlayerItem(url: #require(URL(string: "http://127.0.0.1:1/stream.m3u8")))
        let watching = Task { await TVCameraPlayback.follow(item, of: AVPlayer()) }
        watching.cancel()
        await watching.value
    }
}
