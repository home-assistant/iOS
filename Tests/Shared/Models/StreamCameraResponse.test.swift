import ObjectMapper
@testable import Shared
import Testing

struct StreamCameraResponseTests {
    @Test func theFallbackStreamsTheEntitysMJPEGProxy() {
        let response = StreamCameraResponse(fallbackEntityID: "camera.door")
        #expect(response.mjpegPath == "/api/camera_proxy_stream/camera.door")
        #expect(response.hlsPath == nil)
    }

    @Test func aResponseWithoutAnyPathIsNotAStream() {
        #expect(Mapper<StreamCameraResponse>().map(JSON: ["message": "error"]) == nil)
    }
}
