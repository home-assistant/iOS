#if !os(macOS)
import Foundation
import Shared

/// Receives a camera over WebRTC and republishes it from the phone as an HLS stream with very short
/// segments. CarPlay's video player only plays what `AVPlayer` can, which WebRTC is not, and Home
/// Assistant's own HLS keeps `AVPlayer` more than twenty seconds behind live.
///
/// Video only: playing WebRTC audio reconfigures the audio session the car's display depends on.
final class CarPlayCameraLiveBridge: CarPlayCameraLiveBridging {
    enum BridgeError: Error, Equatable {
        case webRTCFailed
        case timedOut
    }

    /// After this long without video, Home Assistant's HLS stream is the faster way to a picture.
    static let videoTimeout: TimeInterval = 12

    var onFailure: ((Error) -> Void)?

    private let webRTC: WebRTCViewPlayerViewModel
    private let segmenter: CarPlayCameraSegmenter
    private let server: CarPlayCameraHLSServer
    private let videoTimeout: TimeInterval
    private var continuation: CheckedContinuation<URL, Error>?
    private var watchdog: DispatchWorkItem?

    init(
        haServer: Server,
        cameraEntityId: String,
        segmenter: CarPlayCameraSegmenter = CarPlayCameraSegmenter(),
        server: CarPlayCameraHLSServer = CarPlayCameraHLSServer(),
        videoTimeout: TimeInterval = videoTimeout,
        makeClient: @escaping (WebRTCClientConfiguration) -> WebRTCStreamClient = {
            WebRTCClient(configuration: $0, media: .videoOnly)
        }
    ) {
        self.webRTC = WebRTCViewPlayerViewModel(
            server: haServer,
            cameraEntityId: cameraEntityId,
            makeClient: makeClient
        )
        self.segmenter = segmenter
        self.server = server
        self.videoTimeout = videoTimeout
    }

    @MainActor
    func start() async throws -> URL {
        connectParts()
        webRTC.attach(renderer: segmenter)
        webRTC.start()
        expectVideo()
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            server.start()
        }
    }

    func stop() {
        onFailure = nil
        watchdog?.cancel()
        finishStart(with: .failure(CancellationError()))
        webRTC.onFailure = nil
        webRTC.stop()
        segmenter.stop()
        server.stop()
    }

    private func connectParts() {
        webRTC.onFailure = { [weak self] in self?.fail(BridgeError.webRTCFailed) }
        segmenter.onVideo = { [weak self] in
            DispatchQueue.main.async {
                // Also after WebRTC had to connect again, which makes it wait for a first frame once more.
                self?.webRTC.handleVideoRendered()
                self?.expectVideo()
            }
        }
        segmenter.onInitializationSegment = { [server] in server.setInitializationSegment($0) }
        segmenter.onSegment = { [server] in server.add(segment: $0, duration: $1) }
        segmenter.onFailure = { [weak self] in self?.fail($0) }
        server.onListening = { [weak self] url in
            DispatchQueue.main.async { self?.finishStart(with: .success(url)) }
        }
        server.onFailure = { [weak self] in self?.fail($0) }
    }

    /// Fails unless there is video, or more of it, in time.
    private func expectVideo() {
        watchdog?.cancel()
        let watchdog = DispatchWorkItem { [weak self] in self?.fail(BridgeError.timedOut) }
        self.watchdog = watchdog
        DispatchQueue.main.asyncAfter(deadline: .now() + videoTimeout, execute: watchdog)
    }

    private func fail(_ error: Error) {
        DispatchQueue.main.async { [self] in
            Current.Log.error("CarPlay camera bridge failed: \(error)")
            finishStart(with: .failure(error))
            onFailure?(error)
        }
    }

    private func finishStart(with result: Result<URL, Error>) {
        continuation?.resume(with: result)
        continuation = nil
    }
}
#endif
