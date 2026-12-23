import CoreMedia
@testable import HomeAssistant
import Testing
import WebRTC

/// Video frames as WebRTC hands them over, on a clock of their own so that a second of video doesn't
/// take a second.
final class CameraFrames {
    private let lock = NSLock()
    private var frameCount: Int64 = 0

    var currentTime: CMTime {
        lock.withLock { CMTime(value: frameCount, timescale: 20) }
    }

    /// Sends frames until the condition holds, or for ten minutes of video.
    @MainActor
    func send(
        _ frame: RTCVideoFrame,
        to segmenter: CarPlayCameraSegmenter,
        until condition: () -> Bool
    ) async -> Bool {
        for _ in 0 ..< 12000 where !condition() {
            lock.withLock { frameCount += 1 }
            segmenter.renderFrame(frame)
            try? await Task.sleep(nanoseconds: 5_000_000)
        }
        return condition()
    }

    /// What the hardware decoder produces.
    static func decodedInHardware(width: Int = 320, height: Int = 180) throws -> RTCVideoFrame {
        var pixelBuffer: CVPixelBuffer?
        CVPixelBufferCreate(
            nil,
            width,
            height,
            kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            [kCVPixelBufferIOSurfacePropertiesKey: [:]] as CFDictionary,
            &pixelBuffer
        )
        let buffer = try RTCCVPixelBuffer(pixelBuffer: #require(pixelBuffer))
        return RTCVideoFrame(buffer: buffer, rotation: ._0, timeStampNs: 0)
    }

    /// What a software decoder produces.
    static func decodedInSoftware() -> RTCVideoFrame {
        let buffer = RTCMutableI420Buffer(width: 320, height: 180)
        memset(buffer.mutableDataY, 128, Int(buffer.strideY * buffer.height))
        memset(buffer.mutableDataU, 128, Int(buffer.strideU * buffer.chromaHeight))
        memset(buffer.mutableDataV, 128, Int(buffer.strideV * buffer.chromaHeight))
        return RTCVideoFrame(buffer: buffer, rotation: ._0, timeStampNs: 0)
    }
}
