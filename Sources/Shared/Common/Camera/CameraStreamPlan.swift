import Foundation

/// Decides which players to try for a camera, and in what order.
///
/// The frontend's `ha-camera-stream` picks its player from `frontend_stream_types` instead of
/// probing: no stream type means the MJPEG proxy, `hls` alone means the HLS player, and WebRTC is
/// preferred whenever the camera offers it. This mirrors that choice.
///
/// The app keeps a cascade after that first choice. Like the browser, it mounts HLS next to WebRTC
/// when a camera offers both and hides the one that loses; see `CameraPlayerPlayback`.
///
/// Every platform plans through here, so a camera falls back the same way on each of them. A player
/// the platform cannot run is left out of the plan rather than tried and failed; see
/// `CameraPlayerType.supportedOnThisPlatform`.
public enum CameraStreamPlan {
    /// The players to try, most preferred first. Always ends in `.mjpeg`, which needs no stream
    /// support at all and so is the last thing that can still show a picture.
    public static func players(
        for capabilities: CameraCapabilities?,
        supported: [CameraPlayerType] = CameraPlayerType.supportedOnThisPlatform
    ) -> [CameraPlayerType] {
        guard let capabilities else {
            // No capabilities to go on (the request failed, or the server predates the command):
            // try everything, which is what the player did before it asked.
            return [.webRTC, .hls, .mjpeg].filter(supported.contains)
        }

        var players: [CameraPlayerType] = []
        if capabilities.frontendStreamTypes.contains(.webRTC) {
            players.append(.webRTC)
        }
        if capabilities.frontendStreamTypes.contains(.hls) {
            players.append(.hls)
        }
        players.append(.mjpeg)
        return players.filter(supported.contains)
    }

    /// The players to try given how the capabilities request went.
    ///
    /// A request the server never answered means its WebSocket is not carrying commands, and WebRTC
    /// signaling runs over that same socket: starting there would only spend the connection gate's
    /// wait before cascading. HLS (`stream_camera` over the webhook) and the MJPEG proxy go over
    /// HTTP and play while the socket is still coming back.
    public static func players(
        for outcome: CameraCapabilitiesFetchOutcome,
        supported: [CameraPlayerType] = CameraPlayerType.supportedOnThisPlatform
    ) -> [CameraPlayerType] {
        switch outcome {
        case let .answered(capabilities):
            return players(for: capabilities, supported: supported)
        case .unanswered:
            return [.hls, .mjpeg].filter(supported.contains)
        }
    }
}
