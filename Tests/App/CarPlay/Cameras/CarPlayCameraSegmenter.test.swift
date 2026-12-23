import Foundation
@testable import HomeAssistant
import SharedTesting
import Testing
import WebRTC

@MainActor
struct CarPlayCameraSegmenterTests {
    private final class Output {
        private let lock = NSLock()
        private var _videoReports = 0
        private var _initialization: Data?
        private var _durations: [TimeInterval] = []
        private var _failures = 0

        var videoReports: Int { lock.withLock { _videoReports } }
        var initialization: Data? { lock.withLock { _initialization } }
        var durations: [TimeInterval] { lock.withLock { _durations } }
        var failures: Int { lock.withLock { _failures } }

        init(of segmenter: CarPlayCameraSegmenter) {
            segmenter.onVideo = { [weak self] in self?.lock.withLock { self?._videoReports += 1 } }
            segmenter.onInitializationSegment = { [weak self] data in
                self?.lock.withLock { self?._initialization = data }
            }
            segmenter.onSegment = { [weak self] _, duration in
                self?.lock.withLock { self?._durations.append(duration) }
            }
            segmenter.onFailure = { [weak self] _ in self?.lock.withLock { self?._failures += 1 } }
        }
    }

    /// Long segments are what kept the player seconds behind live, so they have to stay short.
    @Test(arguments: [true, false])
    func framesBecomeShortSegments(isDecodedInHardware: Bool) async throws {
        let frames = CameraFrames()
        let segmenter = CarPlayCameraSegmenter(currentTime: { frames.currentTime })
        let output = Output(of: segmenter)
        let frame = try isDecodedInHardware ? CameraFrames.decodedInHardware() : CameraFrames.decodedInSoftware()
        segmenter.setSize(CGSize(width: 320, height: 180))
        segmenter.renderFrame(nil)

        let isSegmented = await frames.send(frame, to: segmenter) { output.durations.count >= 3 }
        segmenter.stop()

        #expect(isSegmented)
        #expect(output.videoReports >= 1)
        #expect(output.initialization?.isEmpty == false)
        #expect(output.durations.allSatisfy { $0 > 0 && $0 < 1 })
        #expect(output.failures == 0)
    }

    /// Scaling this down leaves less than a pixel of height, which the writer raises an exception for.
    @Test func anExtremelyWideStreamIsNoProblem() async throws {
        let frames = CameraFrames()
        let segmenter = CarPlayCameraSegmenter(currentTime: { frames.currentTime })
        let output = Output(of: segmenter)

        let frame = try CameraFrames.decodedInHardware(width: 4000, height: 2)
        let hasStarted = await frames.send(frame, to: segmenter) { output.videoReports > 0 }
        segmenter.stop()

        #expect(hasStarted)
    }

    /// A camera that skips a moment would leave the player without anything to load.
    @Test func theLastFrameStaysUpWhileTheCameraIsQuiet() async throws {
        let segmenter = CarPlayCameraSegmenter()
        let output = Output(of: segmenter)
        defer { segmenter.stop() }

        try segmenter.renderFrame(CameraFrames.decodedInHardware())

        let goesOn = await LoadTolerantDeadline.waitUntil { output.durations.count >= 3 }
        #expect(goesOn)
        #expect(output.videoReports == 1, "a repeated frame says nothing about the camera")
    }

    @Test func nothingIsSegmentedAfterStopping() async throws {
        let frames = CameraFrames()
        let segmenter = CarPlayCameraSegmenter(currentTime: { frames.currentTime })
        let output = Output(of: segmenter)
        segmenter.stop()

        var sent = 0
        _ = try await frames.send(CameraFrames.decodedInHardware(), to: segmenter) {
            sent += 1
            return sent > 10
        }

        #expect(output.videoReports == 0)
        #expect(output.failures == 0)
    }

    @Test func aStreamThatCannotBeEncodedIsReportedOnce() async throws {
        let frames = CameraFrames()
        let segmenter = CarPlayCameraSegmenter(currentTime: { frames.currentTime })
        let output = Output(of: segmenter)

        let hasFailed = try await frames.send(
            CameraFrames.unusable(),
            to: segmenter
        ) { output.failures > 0 }

        #expect(hasFailed)
        #expect(output.failures == 1)
        #expect(output.durations.isEmpty)
    }
}
