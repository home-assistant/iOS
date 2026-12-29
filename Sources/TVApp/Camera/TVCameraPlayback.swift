import AVFoundation
import Combine

/// Follows a camera's HLS stream: keeps it at what is live, and says when it is over.
enum TVCameraPlayback {
    private enum Event {
        case stalled
        case failed
    }

    /// Returns when the stream failed, or the task was cancelled.
    @MainActor
    static func follow(_ item: AVPlayerItem, of player: AVPlayer) async {
        let center = NotificationCenter.default
        let events = Publishers.Merge3(
            center.publisher(for: AVPlayerItem.playbackStalledNotification, object: item).map { _ in Event.stalled },
            center.publisher(for: AVPlayerItem.failedToPlayToEndTimeNotification, object: item).map { _ in .failed },
            item.publisher(for: \.status).filter { $0 == .failed }.map { _ in .failed }
        )
        for await event in events.buffer(size: 10, prefetch: .byRequest, whenFull: .dropOldest).values {
            switch event {
            case .stalled:
                // It goes on from where it was, and so behind: it is sent to what is live.
                await player.seek(to: .positiveInfinity)
                player.play()
            case .failed:
                return
            }
        }
    }
}
