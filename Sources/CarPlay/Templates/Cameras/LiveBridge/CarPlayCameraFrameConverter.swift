#if !os(macOS)
import Shared
import VideoToolbox
import WebRTC

/// Turns WebRTC frames into upright images the video encoder takes.
final class CarPlayCameraFrameConverter {
    private var rotationSession: VTPixelRotationSession?

    func pixelBuffer(from frame: RTCVideoFrame) -> CVPixelBuffer? {
        let pixelBuffer = (frame.buffer as? RTCCVPixelBuffer)?.pixelBuffer ?? Self.interleaved(frame.buffer.toI420())
        // WebRTC sends the rotation next to the image, which stays as the camera's sensor saw it.
        switch frame.rotation {
        case ._90: return pixelBuffer.flatMap { rotated($0, by: kVTRotation_CW90, swapsSides: true) }
        case ._180: return pixelBuffer.flatMap { rotated($0, by: kVTRotation_180, swapsSides: false) }
        case ._270: return pixelBuffer.flatMap { rotated($0, by: kVTRotation_CCW90, swapsSides: true) }
        default: return pixelBuffer
        }
    }

    private func rotated(_ source: CVPixelBuffer, by rotation: CFString, swapsSides: Bool) -> CVPixelBuffer? {
        if rotationSession == nil {
            VTPixelRotationSessionCreate(nil, &rotationSession)
        }
        let width = CVPixelBufferGetWidth(source)
        let height = CVPixelBufferGetHeight(source)
        guard let rotationSession, let destination = Self.makePixelBuffer(
            width: swapsSides ? height : width,
            height: swapsSides ? width : height
        ) else { return nil }
        VTSessionSetProperty(rotationSession, key: kVTPixelRotationPropertyKey_Rotation, value: rotation)
        return VTPixelRotationSessionRotateImage(rotationSession, source, destination) == noErr ? destination : nil
    }

    private static func makePixelBuffer(width: Int, height: Int) -> CVPixelBuffer? {
        var pixelBuffer: CVPixelBuffer?
        CVPixelBufferCreate(
            nil,
            width,
            height,
            kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            [kCVPixelBufferIOSurfacePropertiesKey: [:]] as CFDictionary,
            &pixelBuffer
        )
        return pixelBuffer
    }

    /// Software decoders hand over separate U and V planes, while the encoder takes them interleaved.
    private static func interleaved(_ source: RTCI420BufferProtocol) -> CVPixelBuffer? {
        guard let pixelBuffer = makePixelBuffer(width: Int(source.width), height: Int(source.height)),
              CVPixelBufferLockBaseAddress(pixelBuffer, []) == kCVReturnSuccess,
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
#endif
