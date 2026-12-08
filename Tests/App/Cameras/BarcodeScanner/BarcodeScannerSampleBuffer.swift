import CoreMedia
import CoreVideo

/// Builds video sample buffers like the ones the camera's video output delivers.
enum BarcodeScannerSampleBuffer {
    enum BuildError: Error {
        case failed(OSStatus)
    }

    static func make(width: Int, height: Int) throws -> CMSampleBuffer {
        var pixelBuffer: CVPixelBuffer?
        let created = CVPixelBufferCreate(
            kCFAllocatorDefault,
            width,
            height,
            kCVPixelFormatType_32BGRA,
            nil,
            &pixelBuffer
        )
        guard created == kCVReturnSuccess, let pixelBuffer else { throw BuildError.failed(created) }

        var format: CMVideoFormatDescription?
        let described = CMVideoFormatDescriptionCreateForImageBuffer(
            allocator: kCFAllocatorDefault,
            imageBuffer: pixelBuffer,
            formatDescriptionOut: &format
        )
        guard described == noErr, let format else { throw BuildError.failed(described) }

        var timing = CMSampleTimingInfo(duration: .invalid, presentationTimeStamp: .zero, decodeTimeStamp: .invalid)
        var sampleBuffer: CMSampleBuffer?
        let sampled = CMSampleBufferCreateReadyWithImageBuffer(
            allocator: kCFAllocatorDefault,
            imageBuffer: pixelBuffer,
            formatDescription: format,
            sampleTiming: &timing,
            sampleBufferOut: &sampleBuffer
        )
        guard sampled == noErr, let sampleBuffer else { throw BuildError.failed(sampled) }
        return sampleBuffer
    }
}
