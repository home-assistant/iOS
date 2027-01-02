import AVFoundation

/// A Mac has no audio session: what records opens the microphone itself.
enum AssistRecordingAudioSession {
    #if os(macOS)
    static func deactivateIfRecording() {}
    #else
    static let category: AVAudioSession.Category = .playAndRecord
    static let mode: AVAudioSession.Mode = .default
    static let options: AVAudioSession.CategoryOptions = [.allowBluetoothHFP, .allowBluetoothA2DP, .defaultToSpeaker]

    static func setCategory(on audioSession: AVAudioSession = .sharedInstance()) throws {
        try audioSession.setCategory(category, mode: mode, options: options)
    }

    static func deactivateIfRecording(_ audioSession: AVAudioSession = .sharedInstance()) {
        guard audioSession.category == category else { return }
        try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
    }
    #endif
}
