import AVFoundation
@testable import HomeAssistant
import SharedTesting
import Testing
import WebRTC

/// The playout-only audio device WebRTC plays remote camera audio through: it brings up a RemoteIO
/// unit that pulls audio from WebRTC, and never opens the microphone.
///
/// `.sharedState`: playout activates and deactivates the process-wide audio session.
@Suite(.sharedState)
struct PlaybackOnlyRTCAudioDeviceTests {
    @Test func playoutCannotStartBeforeTheDeviceIsInitialized() {
        let device = PlaybackOnlyRTCAudioDevice()

        #expect(!device.initializePlayout())
        #expect(!device.startPlayout())
        #expect(!device.isPlayoutInitialized)
        #expect(!device.isPlaying)
        // Nothing to stop yet, which counts as stopped.
        #expect(device.stopPlayout())
    }

    @Test func playsOutWhatWebRTCHandsItAndTearsDown() async throws {
        let device = PlaybackOnlyRTCAudioDevice()
        let delegate = FakeRTCAudioDeviceDelegate()
        defer { _ = device.terminateDevice() }

        #expect(device.initialize(with: delegate))
        #expect(device.isInitialized)

        #expect(device.initializePlayout())
        #expect(device.isPlayoutInitialized)
        // A second call keeps the unit already set up.
        #expect(device.initializePlayout())

        #expect(device.startPlayout())
        #expect(device.isPlaying)
        #expect(device.startPlayout())

        // The output unit renders by asking WebRTC for audio.
        let deadline = Date().addingTimeInterval(30)
        while delegate.playoutRequestCount == 0, Date() < deadline {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        #expect(delegate.playoutRequestCount > 0)

        #expect(device.stopPlayout())
        #expect(!device.isPlaying)

        #expect(device.terminateDevice())
        #expect(!device.isInitialized)
        #expect(!device.isPlayoutInitialized)
    }

    @Test func recordingNeverTouchesTheMicrophone() {
        let device = PlaybackOnlyRTCAudioDevice()

        #expect(device.initializeRecording())
        #expect(device.isRecordingInitialized)
        #expect(device.startRecording())
        #expect(!device.isRecording)
        #expect(device.stopRecording())
        #expect(!device.isRecording)
        #expect(device.inputNumberOfChannels == 0)
        #expect(device.outputNumberOfChannels == 1)
        #expect(device.deviceOutputSampleRate == 48000)
    }
}
