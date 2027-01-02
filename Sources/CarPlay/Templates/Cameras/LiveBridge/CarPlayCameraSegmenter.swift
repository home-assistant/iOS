#if !os(macOS)
import AVFoundation
import Shared
import UniformTypeIdentifiers
import WebRTC

/// Turns the frames of a WebRTC stream into short fragmented MP4 segments, ready to be served as HLS.
final class CarPlayCameraSegmenter: NSObject {
    /// Playback starts once there are a few segments, so shorter ones start it sooner.
    private static let segmentDuration: TimeInterval = 0.5
    private static let maximumSide: CGFloat = 1280
    private static let bitRate = 4_000_000
    /// Segments can't start before zero once the encoder shifts them, so leave some room.
    private static let timeOffset = CMTime(seconds: 10, preferredTimescale: 600)

    /// How long a frame stays up before it's sent again. HLS wants segments of about the same length, also
    /// when the camera sends little or skips a moment.
    private static let repeatInterval: TimeInterval = 0.2
    private static let reportInterval = CMTime(seconds: 1, preferredTimescale: 600)

    /// Called on the segmenter's queue, about once per second while the camera sends video.
    var onVideo: (() -> Void)?
    var onInitializationSegment: ((Data) -> Void)?
    var onSegment: ((Data, TimeInterval) -> Void)?
    var onFailure: ((Error) -> Void)?

    private let queue = DispatchQueue(label: "carplay-camera-segmenter")
    private let currentTime: () -> CMTime
    private let converter = CarPlayCameraFrameConverter()
    private var writer: AVAssetWriter?
    private var input: AVAssetWriterInput?
    private var adaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var baseTime: CMTime?
    private var lastTime = CMTime.invalid
    private var lastImage: CVPixelBuffer?
    private var lastReport: CMTime?
    private var repeatTimer: DispatchSourceTimer?
    private var isStopped = false

    init(currentTime: @escaping () -> CMTime = { CMClockGetTime(CMClockGetHostTimeClock()) }) {
        self.currentTime = currentTime
    }

    func stop() {
        queue.async { [self] in
            isStopped = true
            repeatTimer?.cancel()
            repeatTimer = nil
            lastImage = nil
            writer?.cancelWriting()
            writer = nil
            input = nil
            adaptor = nil
        }
    }

    private func receive(_ image: CVPixelBuffer, at time: CMTime) {
        lastImage = image
        append(image, at: time)
        guard !isStopped, lastReport.map({ time - $0 >= Self.reportInterval }) ?? true else { return }
        lastReport = time
        onVideo?()
    }

    private func startRepeating() {
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + Self.repeatInterval, repeating: Self.repeatInterval)
        timer.setEventHandler { [weak self] in
            guard let self, let lastImage, let baseTime else { return }
            let time = currentTime()
            guard (time - baseTime + Self.timeOffset - lastTime).seconds >= Self.repeatInterval else { return }
            append(lastImage, at: time)
        }
        timer.resume()
        repeatTimer = timer
    }

    private func append(_ pixelBuffer: CVPixelBuffer, at hostTime: CMTime) {
        guard !isStopped else { return }
        do {
            if writer == nil {
                try startWriting(
                    width: CVPixelBufferGetWidth(pixelBuffer),
                    height: CVPixelBufferGetHeight(pixelBuffer),
                    at: hostTime
                )
                startRepeating()
            }
            if let writer, writer.status == .failed { throw writer.error ?? CocoaError(.fileWriteUnknown) }
        } catch {
            isStopped = true
            Current.Log.error("CarPlay camera bridge failed to encode: \(error)")
            onFailure?(error)
        }
        guard !isStopped, let input, let adaptor, let baseTime else { return }

        let time = hostTime - baseTime + Self.timeOffset
        guard !lastTime.isValid || time > lastTime, input.isReadyForMoreMediaData else { return }
        lastTime = time
        adaptor.append(pixelBuffer, withPresentationTime: time)
    }

    private func startWriting(width: Int, height: Int, at hostTime: CMTime) throws {
        let scale = min(1, Self.maximumSide / CGFloat(max(width, height)))
        // Encoders need even dimensions, and the writer raises an exception for zero.
        let outputWidth = max(2, Int(CGFloat(width) * scale / 2) * 2)
        let outputHeight = max(2, Int(CGFloat(height) * scale / 2) * 2)

        let writer = AVAssetWriter(contentType: .mpeg4Movie)
        writer.outputFileTypeProfile = .mpeg4AppleHLS
        writer.preferredOutputSegmentInterval = CMTime(
            // Just short of the key frame interval: a key frame that comes slightly early must still end the
            // segment, or it lasts twice as long.
            seconds: Self.segmentDuration * 0.8,
            preferredTimescale: 600
        )
        writer.initialSegmentStartTime = Self.timeOffset
        writer.delegate = self

        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: outputWidth,
            AVVideoHeightKey: outputHeight,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: Self.bitRate,
                // Every segment has to start with a key frame.
                AVVideoMaxKeyFrameIntervalDurationKey: Self.segmentDuration,
                AVVideoAllowFrameReorderingKey: false,
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
            ] as [String: Any],
        ])
        input.expectsMediaDataInRealTime = true
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input)
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? CocoaError(.fileWriteUnknown) }
        writer.startSession(atSourceTime: Self.timeOffset)

        self.writer = writer
        self.input = input
        self.adaptor = adaptor
        baseTime = hostTime
    }
}

extension CarPlayCameraSegmenter: RTCVideoRenderer {
    func setSize(_ size: CGSize) {
        /* The first frame carries the size. */
    }

    func renderFrame(_ frame: RTCVideoFrame?) {
        guard let frame else { return }
        let time = currentTime()
        queue.async { [weak self] in
            guard let self, !isStopped, let image = converter.pixelBuffer(from: frame) else { return }
            receive(image, at: time)
        }
    }
}

extension CarPlayCameraSegmenter: AVAssetWriterDelegate {
    func assetWriter(
        _ writer: AVAssetWriter,
        didOutputSegmentData segmentData: Data,
        segmentType: AVAssetSegmentType,
        segmentReport: AVAssetSegmentReport?
    ) {
        if segmentType == .initialization {
            onInitializationSegment?(segmentData)
        } else {
            onSegment?(segmentData, segmentReport?.trackReports.first?.duration.seconds ?? Self.segmentDuration)
        }
    }
}
#endif
