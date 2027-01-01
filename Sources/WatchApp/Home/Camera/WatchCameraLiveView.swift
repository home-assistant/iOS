import Shared
import SwiftUI

/// A camera's stream, played over the picture of the camera's screen: the best streaming method the
/// watch can play, falling through to the next one when a stream can't be established.
///
/// The watch's counterpart of the phone's `CameraPlayerView`, on the same `CameraStreamPlan` and
/// `CameraPlayerPlayback`. Two things are different on the wrist. WebRTC is never in the plan,
/// because watchOS cannot run it (`CameraPlayerType.supportedOnThisPlatform`). And there is no
/// asking the server what the camera supports first, because `camera/capabilities` is a WebSocket
/// command and the watch has no WebSocket; `stream_camera`, which the HLS player sends anyway,
/// already answers whether the camera has an HLS stream. Where the phone falls back to the MJPEG
/// proxy, the watch asks for the same pictures at the size of its screen.
///
/// Until a stream shows its first frame nothing but a spinner is drawn, so the picture the screen
/// already has stays in view. When no method can play, the error state covers it.
struct WatchCameraLiveView: View {
    @Environment(\.scenePhase) private var scenePhase

    private let entityId: String
    private let serverId: String

    /// The streaming methods to try for the camera and which one is showing.
    @State private var playback = CameraPlayerPlayback()
    /// Changes whenever the camera is started over, so the players are rebuilt rather than reused.
    @State private var attempt = 0
    /// What went wrong with the methods already given up on, for the error screen to list.
    @State private var failures: [Error] = []
    /// False while the app is not in front. Nothing streams with the wrist down: the players go away
    /// with the screen, and the camera starts over when it comes back.
    @State private var isStreaming = false
    /// Whether the stream covers the screen, as the picture under it does. A tap shows all of it.
    @State private var fills = true

    init(entityId: String, serverId: String) {
        self.entityId = entityId
        self.serverId = serverId
    }

    var body: some View {
        ZStack {
            if isStreaming, let server {
                player(on: server)
                    .id(attempt)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            fills.toggle()
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else {
                isStreaming = false
                return
            }
            if attempt > 0 {
                // On its way back to the front the app is active, inactive and active again within a
                // moment. Starting on the first of those would ask the server for a stream that is
                // dropped right away.
                try? await Task.sleep(nanoseconds: 500_000_000)
                guard !Task.isCancelled else { return }
            }
            startOver()
        }
    }

    private var server: Server? {
        Current.servers.all.first { $0.identifier.rawValue == serverId }
    }

    @ViewBuilder
    private func player(on server: Server) -> some View {
        switch playback.visible {
        case .hls:
            WatchCameraHLSPlayerView(server: server, cameraEntityId: entityId, fills: fills) { error in
                advance(from: .hls, after: error)
            }
        case .mjpeg:
            // The place the MJPEG proxy has on the phone; see `WatchCameraPicturesPlayerModel`.
            WatchCameraPicturesPlayerView(
                server: server,
                cameraEntityId: entityId,
                fills: fills,
                earlierFailures: failures,
                onRetry: startOver
            )
        case .webRTC, nil:
            // No plan yet. WebRTC is never in one on the watch.
            WatchCameraLoadingView()
        }
    }

    /// Starts the camera from its most preferred method again.
    private func startOver() {
        // The watch is where a phone finds itself when the server's WebSocket does not answer: only
        // the methods that are plain HTTP are worth trying.
        playback.start(with: CameraStreamPlan.players(for: .unanswered))
        failures = []
        attempt += 1
        isStreaming = true
    }

    /// Moves to the next streaming method after `player` failed with `error`.
    private func advance(from player: CameraPlayerType, after error: Error) {
        guard let next = playback.advance(from: player) else { return }
        failures.append(error)
        Current.Log.info("Camera \(entityId) could not stream over \(player) on the watch, falling back to \(next)")
    }
}

#Preview {
    WatchCameraLiveView(entityId: "camera.front_door", serverId: "1")
}
