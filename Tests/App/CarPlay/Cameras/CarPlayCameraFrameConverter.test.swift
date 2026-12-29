import CoreVideo
@testable import HomeAssistant
import Testing
import WebRTC

struct CarPlayCameraFrameConverterTests {
    /// Dark, with a bright left half.
    private func frame(rotation: RTCVideoRotation) -> RTCVideoFrame {
        let buffer = RTCMutableI420Buffer(width: 320, height: 160)
        for row in 0 ..< Int(buffer.height) {
            let line = buffer.mutableDataY + row * Int(buffer.strideY)
            memset(line, 200, 160)
            memset(line + 160, 40, 160)
        }
        memset(buffer.mutableDataU, 128, Int(buffer.strideU * buffer.chromaHeight))
        memset(buffer.mutableDataV, 128, Int(buffer.strideV * buffer.chromaHeight))
        return RTCVideoFrame(buffer: buffer, rotation: rotation, timeStampNs: 0)
    }

    private func isBright(_ image: CVPixelBuffer, x: Int, y: Int) throws -> Bool {
        CVPixelBufferLockBaseAddress(image, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(image, .readOnly) }
        let luma = try #require(CVPixelBufferGetBaseAddressOfPlane(image, 0))
        let offset = y * CVPixelBufferGetBytesPerRowOfPlane(image, 0) + x
        return luma.load(fromByteOffset: offset, as: UInt8.self) > 120
    }

    /// The rotation says how far to turn the image clockwise to see it upright, so its left half ends up
    /// at the top, the right and the bottom.
    @Test(arguments: [
        (RTCVideoRotation._0, 320, 160, (20, 80)),
        (._90, 160, 320, (80, 20)),
        (._180, 320, 160, (300, 80)),
        (._270, 160, 320, (80, 300)),
    ])
    func imagesAreTurnedUpright(
        rotation: RTCVideoRotation,
        width: Int,
        height: Int,
        bright: (x: Int, y: Int)
    ) throws {
        let converter = CarPlayCameraFrameConverter()

        let image = try #require(converter.pixelBuffer(from: frame(rotation: rotation)))

        #expect(CVPixelBufferGetWidth(image) == width)
        #expect(CVPixelBufferGetHeight(image) == height)
        let isBrightThere = try isBright(image, x: bright.x, y: bright.y)
        let isBrightOpposite = try isBright(image, x: width - 1 - bright.x, y: height - 1 - bright.y)
        #expect(isBrightThere)
        #expect(!isBrightOpposite)
    }
}
