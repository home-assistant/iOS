import AVFoundation
import Foundation
import Shared

protocol AudioRecorderProtocol {
    var delegate: AudioRecorderDelegate? { get set }
    var audioSampleRate: Double? { get }
    var managesAudioSession: Bool { get set }
    func startRecording()
    func stopRecording()
}

protocol AudioRecorderDelegate: AnyObject {
    func didOutputSample(data: Data)
    func didStartRecording(with sampleRate: Double)
    func didStopRecording()
    func didFailToRecord(error: Error)
    /// Normalized microphone input level (0...1) emitted while recording, for UI feedback.
    func didUpdateAudioLevel(_ level: Float)
}

extension AudioRecorderDelegate {
    func didUpdateAudioLevel(_ level: Float) {}
}

enum AudioRecorderError: Error {
    case captureDeviceUnavailable
}

final class AudioRecorder: NSObject, AudioRecorderProtocol {
    private enum Constants {
        /// Window of microphone average power (dBFS) mapped onto the 0...1 level. Kept narrow on purpose:
        /// normal speech averages around -35...-18 dBFS, so a wider window leaves the orb barely moving.
        static let powerFloor: Float = -45
        static let powerCeiling: Float = -15
        /// Buffers arrive far faster than a screen refresh, and every level costs the main thread a
        /// published change, so they are emitted at about 30 Hz instead of once per buffer.
        static let levelInterval: TimeInterval = 1.0 / 30
        #if os(macOS)
        /// The rate the capture output is asked to convert to on a Mac, where there is no audio
        /// session to state a preference on. It is the rate Assist pipelines work at.
        static let macSampleRate: Double = 16000
        #endif
    }

    weak var delegate: AudioRecorderDelegate?
    var managesAudioSession = true

    private(set) var audioSampleRate: Double?
    private var captureSession: AVCaptureSession?
    private var ownsAudioSession = false
    /// Only ever read and written on the sample buffer delegate's own queue.
    private var lastLevelEmission: TimeInterval = .zero
    private var audioConverter: AssistAudioConverter?
    private let sampleQueue = DispatchQueue(label: "assist-audio-recorder-samples", qos: .userInteractive)

    /// Everything that touches the capture session runs here. Configuring one blocks: `init` alone
    /// makes a synchronous XPC call to LaunchServices, and `startRunning`/`stopRunning` wait on the
    /// media server, which is enough to hang the main thread for hundreds of milliseconds. A serial
    /// queue also keeps a stop from overtaking the start it belongs to.
    private let sessionQueue = DispatchQueue(label: "assist-audio-recorder-session", qos: .userInitiated)

    /// Looks up the microphone to record from; tests pass one that finds none.
    private let captureDevice: () -> AVCaptureDevice?

    init(captureDevice: @escaping () -> AVCaptureDevice? = { AVCaptureDevice.default(for: .audio) }) {
        self.captureDevice = captureDevice
        super.init()
        registerForRecordingNotifications()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func startRecording() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            setupAudioRecorder()
            // A failed setup has already told the delegate why.
            guard let captureSession else { return }
            guard let audioSampleRate else {
                Current.Log.error("No sample rate available to start recording")
                return
            }
            captureSession.startRunning()
            delegate?.didStartRecording(with: audioSampleRate)
        }
    }

    func stopRecording() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            captureSession?.stopRunning()
            releaseAudioSession()
            delegate?.didStopRecording()
        }
    }

    #if os(iOS)
    func activateAudioSession(_ audioSession: AVAudioSession = .sharedInstance()) throws {
        try audioSession.setActive(false)
        try AssistRecordingAudioSession.setCategory(on: audioSession)
        try audioSession.setPreferredSampleRate(16000.0)
        try audioSession.setActive(true)
        ownsAudioSession = true
    }
    #endif

    private func releaseAudioSession() {
        guard ownsAudioSession else { return }
        ownsAudioSession = false
        DispatchQueue.main.sync {
            AssistRecordingAudioSession.deactivateIfRecording()
        }
    }

    /// A capture output for a new recording: conversion starts afresh, and buffers arrive in order on the
    /// serial sample queue.
    func makeAudioOutput() -> AVCaptureAudioDataOutput {
        // Session preferences do not guarantee the capture device's rate or channel count.
        // Every buffer is converted before sending, so advertise the converted format.
        audioSampleRate = AssistAudioConverter.sampleRate
        sampleQueue.sync {
            audioConverter = AssistAudioConverter()
            lastLevelEmission = .zero
        }
        let audioOutput = AVCaptureAudioDataOutput()
        audioOutput.setSampleBufferDelegate(self, queue: sampleQueue)
        return audioOutput
    }

    private func setupAudioRecorder() {
        captureSession = nil
        audioSampleRate = nil
        do {
            #if !os(macOS)
            if managesAudioSession {
                try activateAudioSession()
            }
            #endif
            guard let captureDevice = captureDevice() else {
                throw AudioRecorderError.captureDeviceUnavailable
            }
            let audioInput = try AVCaptureDeviceInput(device: captureDevice)

            captureSession = AVCaptureSession()
            #if !os(macOS)
            captureSession?.automaticallyConfiguresApplicationAudioSession = false
            #endif
            captureSession?.addInput(audioInput)
            captureSession?.addOutput(makeAudioOutput())
        } catch {
            releaseAudioSession()
            Current.Log.error("Error starting audio streaming: \(error.localizedDescription)")
            delegate?.didFailToRecord(error: error)
        }
    }

    private func registerForRecordingNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(sessionDidStopRunning),
            name: .AVCaptureSessionDidStopRunning,
            object: captureSession
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(sessionRuntimeError),
            name: .AVCaptureSessionRuntimeError,
            object: captureSession
        )
    }

    @objc private func sessionDidStopRunning(notification: Notification) {
        delegate?.didStopRecording()
    }

    @objc private func sessionRuntimeError(notification: Notification) {
        if let error = notification.userInfo?[AVCaptureSessionErrorKey] as? AVError {
            let message = "AVCaptureSession runtime error: \(error)"
            Current.Log.error(message)
            delegate?.didFailToRecord(error: error)
        }
        delegate?.didStopRecording()
    }
}

extension AudioRecorder: AVCaptureAudioDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let audioConverter else { return }
        let data: Data
        do {
            data = try audioConverter.convert(sampleBuffer)
        } catch {
            // Never forward bytes in an unknown format after conversion fails.
            self.audioConverter = nil
            Current.Log.error("Failed to convert Assist audio: \(String(describing: error))")
            delegate?.didFailToRecord(error: error)
            stopRecording()
            return
        }

        let now = ProcessInfo.processInfo.systemUptime
        if now - lastLevelEmission >= Constants.levelInterval,
           let averagePower = connection.audioChannels.first?.averagePowerLevel {
            lastLevelEmission = now
            let range = Constants.powerCeiling - Constants.powerFloor
            let level = max(0, min(1, (averagePower - Constants.powerFloor) / range))
            delegate?.didUpdateAudioLevel(level)
        }

        if !data.isEmpty {
            delegate?.didOutputSample(data: data)
        }
    }
}
