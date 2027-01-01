import AVKit
import Shared
import SwiftUI

/// A camera's HLS stream on the watch, drawn over the picture of the camera's screen.
///
/// `VideoPlayer` is the only thing on watchOS that draws an `AVPlayer`'s video, and it comes with
/// the system's playback controls: a tap pauses the video and covers it with a scrubber and a Done
/// button. None of that suits a live camera, so touches are kept from reaching it.
struct WatchCameraHLSPlayerView: View {
    @StateObject private var model: WatchCameraHLSPlayerModel
    private let fills: Bool

    /// The model is built inside `StateObject`'s autoclosure, so nothing is asked of the server
    /// until the player is actually on screen.
    ///
    /// - Parameters:
    ///   - fills: whether the video covers the screen, as the picture under it does, or shows whole.
    ///   - onUnsupported: called with what went wrong when the stream cannot be played, for the next
    ///     method to take over.
    init(server: Server, cameraEntityId: String, fills: Bool, onUnsupported: @escaping (Error) -> Void) {
        self._model = .init(wrappedValue: WatchCameraHLSPlayerModel(
            server: server,
            cameraEntityId: cameraEntityId,
            onUnsupported: onUnsupported
        ))
        self.fills = fills
    }

    var body: some View {
        GeometryReader { proxy in
            let size = WatchCameraStream.size(of: model.videoSize, in: proxy.size, fills: fills)
            ZStack {
                if let player = model.player {
                    // In place from the start, so the first frame has somewhere to go, and shown once
                    // there is one: until then the camera's picture is better than a black screen.
                    VideoPlayer(player: player)
                        .frame(width: size.width, height: size.height)
                        .allowsHitTesting(false)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .background(.black)
                        .clipped()
                        .opacity(model.hasVideo ? 1 : 0)
                }
                if model.isLoading {
                    WatchCameraLoadingView()
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .overlay(alignment: .bottomTrailing) {
                if model.hasVideo {
                    // Where the screens with buttons have their trailing one.
                    WatchCameraVolumeControl()
                        .frame(width: 36, height: 36)
                        // The control is a thin ring, which a bright picture swallows.
                        .background(.black.opacity(0.4), in: Circle())
                        .padding(.trailing, 14)
                        .padding(.bottom, 16)
                }
            }
        }
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }
}

#Preview {
    WatchCameraHLSPlayerView(
        server: ServerFixture.standard,
        cameraEntityId: "camera.front_door",
        fills: true,
        onUnsupported: { _ in }
    )
}
