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

    /// Called on the segmenter's queue.
    var onFirstFrame: (() -> Void)?
    var onInitializationSegment: ((Data) -> Void)?
    var onSegment: ((Data, TimeInterval) -> Void)?
    var onFailure: ((Error) -> Void)?

    private let queue = DispatchQueue(label: "carplay-camera-segmenter")
    private let currentTime: () -> CMTime
    private var writer: AVAssetWriter?
    private var input: AVAssetWriterInput?
    private var adaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var baseTime: CMTime?
    private var lastTime = CMTime.invalid
    private var isStopped = false

    init(currentTime: @escaping () -> CMTime = { CMClockGetTime(CMClockGetHostTimeClock()) }) {
        self.currentTime = currentTime
    }

    func stop() {
        queue.async { [self] in
            isStopped = true
            writer?.cancelWriting()
            writer = nil
            input = nil
            adaptor = nil
        }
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
                onFirstFrame?()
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

    private static func pixelBuffer(from frame: RTCVideoFrame) -> CVPixelBuffer? {
        if let buffer = frame.buffer as? RTCCVPixelBuffer {
            return buffer.pixelBuffer
        }
        return pixelBuffer(from: frame.buffer.toI420())
    }

    /// Software decoders hand over separate U and V planes, while the encoder takes them interleaved.
    private static func pixelBuffer(from source: RTCI420BufferProtocol) -> CVPixelBuffer? {
        var created: CVPixelBuffer?
        CVPixelBufferCreate(
            nil,
            Int(source.width),
            Int(source.height),
            kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            [kCVPixelBufferIOSurfacePropertiesKey: [:]] as CFDictionary,
            &created
        )
        guard let pixelBuffer = created, CVPixelBufferLockBaseAddress(pixelBuffer, []) == kCVReturnSuccess,
              let luma = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0),
              let chroma = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 1) else { return nil }
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }

        let lumaStride = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 0)
        for row in 0 ..< Int(source.height) {
            memcpy(luma + row * lumaStride, source.dataY + row * Int(source.strideY), Int(source.width))
        }
        let chromaStride = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 1)
        for row in 0 ..< Int(source.chromaHeight) {
            let destination = (chroma + row * chromaStride).assumingMemoryBound(to: UInt8.self)
            let sourceU = source.dataU + row * Int(source.strideU)
            let sourceV = source.dataV + row * Int(source.strideV)
            for column in 0 ..< Int(source.chromaWidth) {
                destination[column * 2] = sourceU[column]
                destination[column * 2 + 1] = sourceV[column]
            }
        }
        return pixelBuffer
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
            guard let self, let pixelBuffer = Self.pixelBuffer(from: frame) else { return }
            append(pixelBuffer, at: time)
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
