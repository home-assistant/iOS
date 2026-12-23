import Foundation

enum WebRTCClientMedia {
    case playback
    /// Receives video without its audio, for a player that must not touch the audio session.
    case videoOnly
    case microphone

    var recordsMicrophone: Bool {
        self == .microphone
    }
}
