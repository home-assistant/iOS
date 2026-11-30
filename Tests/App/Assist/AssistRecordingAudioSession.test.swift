import AVFoundation
@testable import HomeAssistant
import XCTest

final class AssistRecordingAudioSessionTests: XCTestCase {
    private let audioSession = AVAudioSession.sharedInstance()
    private var originalCategory: AVAudioSession.Category = .soloAmbient
    private var originalMode: AVAudioSession.Mode = .default
    private var originalOptions: AVAudioSession.CategoryOptions = []

    override func setUp() {
        super.setUp()
        originalCategory = audioSession.category
        originalMode = audioSession.mode
        originalOptions = audioSession.categoryOptions
    }

    override func tearDown() {
        try? audioSession.setCategory(originalCategory, mode: originalMode, options: originalOptions)
        super.tearDown()
    }

    func testRecordingKeepsOutputAndAllowsBluetoothHeadsets() throws {
        try AssistRecordingAudioSession.setCategory(on: audioSession)

        XCTAssertEqual(audioSession.category, .playAndRecord)
        XCTAssertEqual(audioSession.mode, .default)
        XCTAssertTrue(audioSession.categoryOptions.contains(.allowBluetoothHFP))
        XCTAssertTrue(audioSession.categoryOptions.contains(.allowBluetoothA2DP))
        XCTAssertTrue(audioSession.categoryOptions.contains(.defaultToSpeaker))
    }

    func testDeactivatingLeavesPlaybackSessionsAlone() throws {
        try audioSession.setCategory(.playback, mode: .default)

        AssistRecordingAudioSession.deactivateIfRecording(audioSession)

        XCTAssertEqual(audioSession.category, .playback)
    }

    func testDeactivatingReleasesARecordingSession() throws {
        try AssistRecordingAudioSession.setCategory(on: audioSession)

        AssistRecordingAudioSession.deactivateIfRecording(audioSession)

        XCTAssertEqual(audioSession.category, AssistRecordingAudioSession.category)
    }

    func testRecorderActivatesARecordingSessionWithAPreferredRate() throws {
        let recorder = AudioRecorder(captureDevice: { nil })

        try recorder.activateAudioSession(audioSession)

        XCTAssertEqual(audioSession.category, AssistRecordingAudioSession.category)
        XCTAssertEqual(audioSession.preferredSampleRate, 16000)
    }

    func testRecorderReleasesTheSessionItActivatedWhenStopped() throws {
        let recorder = AudioRecorder(captureDevice: { nil })
        try recorder.activateAudioSession(audioSession)
        let delegate = MockAudioRecorderDelegate()
        recorder.delegate = delegate
        let stopped = expectation(description: "Recording stops")
        delegate.stopped = { stopped.fulfill() }

        recorder.stopRecording()

        wait(for: [stopped], timeout: 30)
    }
}
