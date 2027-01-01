import Foundation

/// A player a camera can be shown with.
///
/// The order the players are tried in comes from the camera's reported capabilities; see
/// `CameraStreamPlan`.
public enum CameraPlayerType: Equatable, CaseIterable {
    case webRTC
    case hls
    case mjpeg

    public var displayName: String {
        switch self {
        case .webRTC: return "WebRTC"
        case .hls: return "HLS"
        case .mjpeg: return "MJPEG"
        }
    }

    /// The players this platform can run, which is all of them everywhere but on the watch.
    ///
    /// watchOS cannot run WebRTC, and nothing the app does can change that. The media travels over
    /// UDP sockets and the signaling over the server's WebSocket, and watchOS refuses both to an app
    /// that is not in a call or playing audio (TN3135, "Low-level networking on watchOS"). No WebRTC
    /// build has a watchOS slice either. A camera that offers WebRTC is played over HLS or the MJPEG
    /// proxy there, both of which are plain HTTP.
    public static let supportedOnThisPlatform: [CameraPlayerType] = {
        #if os(watchOS)
        return allCases.filter { $0 != .webRTC }
        #else
        return allCases
        #endif
    }()
}
