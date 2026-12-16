import AVFoundation

/// An `AVAudioPlayer` that never reaches the audio output: `play()` reports `playResult` and the
/// calls are counted, so the tone player's bookkeeping can be checked without making a sound.
final class StubToneAudioPlayer: AVAudioPlayer {
    var playResult = true
    private(set) var playCount = 0
    private(set) var stopCount = 0

    override func prepareToPlay() -> Bool {
        true
    }

    override func play() -> Bool {
        playCount += 1
        return playResult
    }

    override func stop() {
        stopCount += 1
    }
}
