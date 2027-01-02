@testable import HomeAssistant
@testable import Shared
import XCTest

/// The player picks its streaming method from what the camera says it supports, the way
/// `ha-camera-stream` does, instead of opening with WebRTC on every camera and finding out by
/// failing.
final class CameraStreamPlanTests: XCTestCase {
    /// A camera with no stream support at all — no `CameraEntityFeature.STREAM` — is exactly the
    /// case the frontend shows the MJPEG proxy for.
    func testACameraThatSupportsNoStreamTypeGoesStraightToMJPEG() {
        let players = CameraStreamPlan.players(for: CameraCapabilities(frontendStreamTypes: []))
        XCTAssertEqual(players, [.mjpeg])
    }

    /// The common `stream`-component camera with no WebRTC provider behind it. Opening with WebRTC
    /// here only earns a rejection from core.
    func testAnHLSOnlyCameraNeverTriesWebRTC() {
        let players = CameraStreamPlan.players(for: CameraCapabilities(frontendStreamTypes: [.hls]))
        XCTAssertEqual(players, [.hls, .mjpeg])
    }

    /// A camera with a native WebRTC implementation, such as Nest, has no HLS stream to fall back
    /// to, so the fallback after WebRTC is the still-image proxy.
    func testAWebRTCOnlyCameraFallsBackToMJPEG() {
        let players = CameraStreamPlan.players(for: CameraCapabilities(frontendStreamTypes: [.webRTC]))
        XCTAssertEqual(players, [.webRTC, .mjpeg])
    }

    /// The go2rtc case: WebRTC is preferred, and HLS is a real fallback rather than a dead end.
    func testACameraThatSupportsBothPrefersWebRTCAndKeepsHLS() {
        let players = CameraStreamPlan.players(for: CameraCapabilities(frontendStreamTypes: [.hls, .webRTC]))
        XCTAssertEqual(players, [.webRTC, .hls, .mjpeg])
    }

    /// When the server can't say — an older core, or a request that failed — the player keeps the
    /// try-everything behaviour rather than refusing to play.
    func testUnknownCapabilitiesTryEveryStreamingMethod() {
        XCTAssertEqual(CameraStreamPlan.players(for: nil), [.webRTC, .hls, .mjpeg])
        XCTAssertEqual(CameraStreamPlan.players(for: .answered(nil)), [.webRTC, .hls, .mjpeg])
    }

    /// An answered request decides the plan exactly as the capabilities alone would.
    func testAnAnsweredRequestPlansFromItsCapabilities() {
        let outcome = CameraCapabilitiesFetchOutcome.answered(CameraCapabilities(frontendStreamTypes: [.hls]))
        XCTAssertEqual(CameraStreamPlan.players(for: outcome), [.hls, .mjpeg])
    }

    /// A request the socket never answered means WebRTC signaling, which needs that same socket,
    /// would only spend its wait before failing; the HTTP-based players still have a chance.
    func testAnUnansweredRequestSkipsWebRTC() {
        XCTAssertEqual(CameraStreamPlan.players(for: .unanswered), [.hls, .mjpeg])
    }

    /// Everywhere the tests run, every player can.
    func testEveryPlayerIsSupportedOffTheWatch() {
        XCTAssertEqual(CameraPlayerType.supportedOnThisPlatform, [.webRTC, .hls, .mjpeg])
    }

    /// The watch cannot run WebRTC, so a camera that offers it is planned as if it did not: the
    /// go2rtc camera plays over HLS, and the one with nothing but WebRTC over the still-image proxy.
    func testAPlatformWithoutWebRTCNeverPlansIt() {
        let watch: [CameraPlayerType] = [.hls, .mjpeg]

        XCTAssertEqual(
            CameraStreamPlan.players(for: CameraCapabilities(frontendStreamTypes: [.hls, .webRTC]), supported: watch),
            [.hls, .mjpeg]
        )
        XCTAssertEqual(
            CameraStreamPlan.players(for: CameraCapabilities(frontendStreamTypes: [.webRTC]), supported: watch),
            [.mjpeg]
        )
        XCTAssertEqual(
            CameraStreamPlan.players(for: CameraCapabilities(frontendStreamTypes: []), supported: watch),
            [.mjpeg]
        )
    }

    /// With nothing to go on, such a platform still tries what it can play, in the same order.
    func testAPlatformWithoutWebRTCTriesTheRestWhenCapabilitiesAreUnknown() {
        let watch: [CameraPlayerType] = [.hls, .mjpeg]

        XCTAssertEqual(CameraStreamPlan.players(for: nil, supported: watch), [.hls, .mjpeg])
        XCTAssertEqual(CameraStreamPlan.players(for: .answered(nil), supported: watch), [.hls, .mjpeg])
        XCTAssertEqual(CameraStreamPlan.players(for: .unanswered, supported: watch), [.hls, .mjpeg])
        XCTAssertEqual(
            CameraStreamPlan.players(
                for: .answered(CameraCapabilities(frontendStreamTypes: [.hls, .webRTC])),
                supported: watch
            ),
            [.hls, .mjpeg]
        )
    }

    /// Only an answered request carries capabilities the player can read two-way audio from.
    func testOnlyAnAnsweredRequestExposesCapabilities() {
        let capabilities = CameraCapabilities(frontendStreamTypes: [.webRTC], twoWayAudio: true)
        XCTAssertEqual(CameraCapabilitiesFetchOutcome.answered(capabilities).capabilities, capabilities)
        XCTAssertNil(CameraCapabilitiesFetchOutcome.answered(nil).capabilities)
        XCTAssertNil(CameraCapabilitiesFetchOutcome.unanswered.capabilities)
    }
}
