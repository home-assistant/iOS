import Foundation
@testable import HomeAssistant

/// Counts the `AudioPlayer` callbacks, which arrive on the main queue.
final class AudioPlayerDelegateSpy: AudioPlayerDelegate {
    private let lock = NSLock()
    private var finishedCount = 0
    private var volumeIsZeroCount = 0

    var finished: Int { lock.withLock { finishedCount } }
    var volumeWasZero: Int { lock.withLock { volumeIsZeroCount } }

    func audioPlayerDidFinishPlaying(_ player: AudioPlayer) {
        lock.withLock { finishedCount += 1 }
    }

    func volumeIsZero() {
        lock.withLock { volumeIsZeroCount += 1 }
    }
}
