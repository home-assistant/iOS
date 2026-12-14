import Foundation
@testable import HomeAssistant
import SharedTesting
import Testing

/// The on-device speech synthesizer speaks a reply and reports when it is done, with the default
/// voice or a chosen one, whether it configures the audio session itself or the caller owns it.
///
/// `.sharedState`: speaking may configure the process-wide audio session.
@Suite(.sharedState)
@MainActor
struct SpeechSynthesizerTests {
    private final class Finished: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0
        var value: Int { lock.withLock { count } }
        func increment() { lock.withLock { count += 1 } }
    }

    @Test(arguments: [true, false])
    func speakingReportsTheEnd(withChosenVoice: Bool) async throws {
        let synthesizer: SpeechSynthesizer
        if withChosenVoice {
            let voice = try await #require(OnDeviceVoiceCatalog.voices().first)
            synthesizer = SpeechSynthesizer(voiceIdentifier: voice.identifier)
            synthesizer.managesAudioSession = false
        } else {
            synthesizer = SpeechSynthesizer()
        }
        let finished = Finished()
        synthesizer.onFinished = { finished.increment() }

        synthesizer.speak("OK")

        await #expect(LoadTolerantDeadline.waitUntil { finished.value == 1 })
        synthesizer.stop()
    }
}
