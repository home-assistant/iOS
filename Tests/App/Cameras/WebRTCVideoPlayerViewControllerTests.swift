@testable import HomeAssistant
@testable import Shared
import Testing
import WebRTC

/// The first frame the WebRTC video view renders ends the loading state and is reported, with its
/// size, to whoever hosts the player.
@MainActor
struct WebRTCVideoPlayerViewControllerTests {
    private final class Reports {
        var started = 0
        var sizes: [CGSize] = []
    }

    @Test func theFirstRenderedFrameIsReported() async {
        let viewModel = WebRTCViewPlayerViewModel(
            server: IdleWebViewController.loopbackServer(),
            cameraEntityId: "camera.front_door"
        )
        viewModel.showLoader = true
        let controller = WebRTCVideoPlayerViewController(viewModel: viewModel)
        let reports = Reports()
        controller.onVideoStarted = { reports.started += 1 }
        controller.onVideoSizeChanged = { reports.sizes.append($0) }

        controller.videoView(RTCMTLVideoView(frame: .zero), didChangeVideoSize: CGSize(width: 640, height: 480))

        let deadline = Date().addingTimeInterval(30)
        while reports.started == 0, Date() < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        #expect(reports.started == 1)
        #expect(reports.sizes == [CGSize(width: 640, height: 480)])
        #expect(!viewModel.showLoader)
    }
}
