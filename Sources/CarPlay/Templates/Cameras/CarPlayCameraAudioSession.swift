#if !os(macOS)
import AVFoundation

/// How the camera player takes and releases the app's audio session.
struct CarPlayCameraAudioSession {
    let activate: () throws -> Void
    let deactivate: () throws -> Void

    /// Long-form video is the only kind iOS sends to another display; other video stays on the phone.
    static let system = CarPlayCameraAudioSession(
        activate: {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .moviePlayback, policy: .longFormVideo)
            try session.setActive(true)
        },
        deactivate: {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    )
}
#endif
