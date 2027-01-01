import AVFoundation
import Shared

/// The audio session of a camera's stream on the watch: plain playback, as Assist's answers use, so
/// the sound comes out of the watch's speaker or the headphones connected to it.
enum WatchCameraAudioSession {
    static func activate() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        } catch {
            // The stream still plays, without sound.
            Current.Log.error("Failed to activate the audio session for a camera: \(error.localizedDescription)")
        }
    }

    /// Hands the audio back to whatever was playing before the camera was opened.
    static func deactivate() {
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            Current.Log.error("Failed to deactivate the audio session of a camera: \(error.localizedDescription)")
        }
    }
}
