import Foundation
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Where the watch finds a camera's streams.
///
/// The watch plays a camera over the two methods that are plain HTTP, HLS and the camera's pictures;
/// see `CameraPlayerType.supportedOnThisPlatform` for why WebRTC is not one of them. Both hang off
/// the URL the watch reaches the server at.
///
/// A server behind a client certificate or a security exception gets HLS too. On the phone the app
/// fetches such a stream for the system's player (`CameraHLSAssetLoader`); watchOS has no way to do
/// that, so the watch downloads the stream's segments itself and plays each one from a file
/// (`WatchCameraHLSPlaylist`, `WatchCameraDownloadedHLSPlayer`).
///
/// The pictures take the place the MJPEG proxy has on the phone. For nearly every camera that proxy
/// is the server sending the camera's picture twice a second, at the camera's full size: a quarter
/// of a megabyte to a megabyte each, which a watch received one of every one to three seconds. The
/// watch asks for the same pictures itself, at the size it draws them, which is a tenth of that.
public enum WatchCameraStream {
    /// How long the HLS player may take to show its first frame before the next method is tried.
    ///
    /// Home Assistant starts the stream worker on the first request and has nothing to serve until
    /// the camera has delivered a few segments, and the player then buffers before it starts: a
    /// stream that was not running took 19 seconds to play against a local test camera, and 9 when
    /// it was. This is well past that, for a player that is not slow but stuck, which unlike a
    /// failed request would otherwise never say so.
    public static let hlsStartupTimeout: TimeInterval = 45

    /// How long a stream that was playing may stand still before the next method is tried.
    ///
    /// When the camera goes away the server stops adding segments, and the player neither fails nor
    /// pauses: it waits, on its last frame, for as long as it is left to. A stream that only fell
    /// behind is back within a few seconds.
    public static let hlsStallTimeout: TimeInterval = 20

    public enum StreamError: LocalizedError, Equatable {
        /// The server has no HLS stream for this camera.
        case noHLSAvailable
        /// The HLS player showed nothing within `hlsStartupTimeout`.
        case hlsNeverStarted
        /// The HLS player stood still for `hlsStallTimeout`.
        case hlsStalled
        /// The server answered with something that is not a picture.
        case noPicture
        /// The server refused the request for a picture, with this status.
        case pictureRefused(statusCode: Int, cameraEntityId: String)

        /// What the error screen shows for it under "Show details", in the words the camera
        /// notification on the iPhone uses for the same failures.
        public var errorDescription: String? {
            switch self {
            case .noHLSAvailable, .hlsNeverStarted, .hlsStalled:
                return L10n.Extensions.NotificationContent.Error.Request.hlsUnavailable
            case .noPicture:
                return L10n.CameraPlayer.Errors.noStreamAvailable
            case let .pictureRefused(statusCode, cameraEntityId):
                switch statusCode {
                case 401, 403:
                    return L10n.Extensions.NotificationContent.Error.Request.authFailed
                case 404:
                    return L10n.Extensions.NotificationContent.Error.Request.entityNotFound(cameraEntityId)
                default:
                    return L10n.Extensions.NotificationContent.Error.Request.other(statusCode)
                }
            }
        }
    }

    /// The size a stream of `video` size is drawn at to cover `bounds` (`fills`), as the picture of the
    /// camera's screen does, or to show all of it. A video that has no size yet takes the bounds.
    public static func size(of video: CGSize, in bounds: CGSize, fills: Bool) -> CGSize {
        guard video.width > 0, video.height > 0, bounds.width > 0, bounds.height > 0 else { return bounds }
        let scales = [bounds.width / video.width, bounds.height / video.height]
        let scale = (fills ? scales.max() : scales.min()) ?? 1
        return CGSize(width: video.width * scale, height: video.height * scale)
    }

    /// What the error screen puts behind "Show details": what each method that was tried said, in
    /// the order they were tried, as the camera notification on the iPhone lists them.
    ///
    /// A server the watch has no URL for comes with where to fix that, as a home item that cannot
    /// run does. An error that does not explain itself (a type and a number) reads as no stream, and
    /// a reason two methods share is given once.
    public static func failureDetails(_ failures: [Error]) -> String {
        var descriptions: [String] = []
        for failure in failures {
            let description: String
            if failure.isNoActiveURLError {
                description = [failure.localizedDescription, L10n.Watch.Home.Run.Error.noActiveUrlHint]
                    .joined(separator: "\n\n")
            } else if failure is LocalizedError {
                description = failure.localizedDescription
            } else {
                description = L10n.CameraPlayer.Errors.noStreamAvailable
            }
            if !descriptions.contains(description) {
                descriptions.append(description)
            }
        }
        return descriptions.joined(separator: "\n\n")
    }

    // MARK: - Pictures

    /// How often the watch asks for a picture, at most: the pace the server's own MJPEG proxy sends
    /// them at, so the watch asks no more of the camera than the proxy would.
    public static let pictureInterval: TimeInterval = 0.5

    /// How many requests in a row may fail before the method is given up. One lost picture or
    /// playlist is not worth an error screen; the camera being gone is.
    public static let failureLimit = 3

    /// The size to ask the server for, in pixels, for a picture drawn in `bounds` points.
    ///
    /// The server answers with the smallest picture it can make that is at least this large both
    /// ways, in the camera's own shape. A picture that covers the screen has to be as tall as the
    /// screen; one shown whole only as wide, so its height is asked for as a wide camera's would be.
    public static func pictureSize(in bounds: CGSize, scale: CGFloat, fills: Bool) -> CGSize {
        let width = (bounds.width * scale).rounded()
        let height = fills ? (bounds.height * scale).rounded() : (width * 9 / 16).rounded()
        return CGSize(width: max(width, 1), height: max(height, 1))
    }

    /// Where the server serves a camera's picture at a given size.
    public static func pictureURL(baseURL: URL, cameraEntityId: String, size: CGSize) -> URL {
        let url = baseURL.appendingPathComponent("api/camera_proxy/\(cameraEntityId)")
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return url }
        components.queryItems = [
            URLQueryItem(name: "width", value: String(Int(size.width))),
            URLQueryItem(name: "height", value: String(Int(size.height))),
        ]
        return components.url ?? url
    }

    public static func pictureRequest(url: URL, token: String) -> URLRequest {
        var request = URLRequest(url: url)
        // A picture that takes longer than this is older than the ones after it would be.
        request.timeoutInterval = 8
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue(HomeAssistantAPI.userAgent, forHTTPHeaderField: "User-Agent")
        return request
    }

    /// The picture in the server's answer, or why there is none.
    public static func picture(from data: Data, statusCode: Int, cameraEntityId: String) throws -> UIImage {
        guard (200 ..< 300).contains(statusCode) else {
            throw StreamError.pictureRefused(statusCode: statusCode, cameraEntityId: cameraEntityId)
        }
        guard let image = UIImage(data: data) else {
            throw StreamError.noPicture
        }
        return image
    }

    #if os(watchOS)
    /// Asks the server for the camera's picture as it is now, at `size` pixels.
    ///
    /// Goes out like every other request of the watch (`ServerRequestPerformer`), so a server behind
    /// a client certificate or a security exception is reached like any other.
    public static func fetchPicture(cameraEntityId: String, server: Server, size: CGSize) async throws -> UIImage {
        // Synchronous URL evaluation, as everywhere else on the watch; see `MagicItem.executeViaREST`.
        guard let baseURL = server.activeURLUsingLastKnownNetworkState() else {
            throw ServerConnectionError.noActiveURL(server.info.name)
        }
        let tokenManager = Current.api(for: server)?.tokenManager ?? TokenManager(server: server)
        let (token, _) = try await tokenManager.bearerToken.asyncValue()
        let request = pictureRequest(
            url: pictureURL(baseURL: baseURL, cameraEntityId: cameraEntityId, size: size),
            token: token
        )
        // Twice a second, so on the watch's own connection rather than through the iPhone.
        let (data, response) = try await ServerRequestPerformer.perform(request, server: server, allowsRelay: false)
        if response.statusCode == 401 {
            // The server rejected a token the client still considered valid; stop asking with it.
            tokenManager.handleAccessTokenRejected(token)
        }
        return try picture(from: data, statusCode: response.statusCode, cameraEntityId: cameraEntityId)
    }
    #endif

    // MARK: - HLS

    /// How often the playlist of a stream the app downloads itself is read for new segments.
    public static let playlistInterval: TimeInterval = 1

    /// The playlist of the stream the server started for `stream_camera`.
    ///
    /// Throws when the camera has no HLS stream, which is how the server answers for a camera that
    /// does not stream. The player then moves on to the camera's pictures.
    public static func hlsURL(for response: StreamCameraResponse, baseURL: URL) throws -> URL {
        guard let hlsPath = response.hlsPath, !hlsPath.isEmpty else {
            throw StreamError.noHLSAvailable
        }
        return CameraHLSStream.playlistURL(baseURL: baseURL, hlsPath: hlsPath)
    }
}
