import Foundation
@testable import Shared
import Testing
import UIKit

/// The watch plays a camera over HLS or as its pictures, both of which hang off the URL it reaches the
/// server at.
struct WatchCameraStreamTests {
    private let baseURL = URL(string: "https://homeassistant.invalid:8123")!
    /// A connection of the test's own: the shared server fixture is changed by suites that may run
    /// beside this one.
    private var connection = ConnectionInfo(
        externalURL: URL(string: "https://homeassistant.invalid:8123"),
        internalURL: nil,
        cloudhookURL: nil,
        remoteUIURL: nil,
        webhookID: "webhook",
        webhookSecret: nil,
        internalSSIDs: nil,
        internalHardwareAddresses: nil,
        isLocalPushEnabled: false,
        securityExceptions: .init(),
        connectionAccessSecurityLevel: .undefined
    )

    private func response(hlsPath: String?) throws -> StreamCameraResponse {
        var json: [String: Any] = ["mjpeg_path": "/api/camera_proxy_stream/camera.front_door"]
        if let hlsPath {
            json["hls_path"] = hlsPath
        }
        return try #require(StreamCameraResponse(JSON: json))
    }

    // MARK: - Pictures

    @Test func aPictureIsAskedForAtTheSizeItIsDrawn() {
        let url = WatchCameraStream.pictureURL(
            baseURL: baseURL,
            cameraEntityId: "camera.front_door",
            size: CGSize(width: 416, height: 496)
        )

        #expect(
            url.absoluteString
                == "https://homeassistant.invalid:8123/api/camera_proxy/camera.front_door?width=416&height=496"
        )
    }

    @Test func aPictureKeepsTheBasePathOfAServerOnASubpath() throws {
        let url = try WatchCameraStream.pictureURL(
            baseURL: #require(URL(string: "https://example.com/ha")),
            cameraEntityId: "camera.front_door",
            size: CGSize(width: 416, height: 234)
        )

        #expect(url.absoluteString == "https://example.com/ha/api/camera_proxy/camera.front_door?width=416&height=234")
    }

    /// The server answers with the smallest picture that is at least the size asked for both ways.
    /// One that covers the screen has to be as tall as the screen; one shown whole only as wide.
    @Test func aPictureThatCoversTheScreenIsAskedForTallerThanOneShownWhole() {
        let screen = CGSize(width: 208, height: 248)

        #expect(WatchCameraStream.pictureSize(in: screen, scale: 2, fills: true) == CGSize(width: 416, height: 496))
        #expect(WatchCameraStream.pictureSize(in: screen, scale: 2, fills: false) == CGSize(width: 416, height: 234))
        // A screen that has no size yet still asks for something the server accepts.
        #expect(WatchCameraStream.pictureSize(in: .zero, scale: 2, fills: true) == CGSize(width: 1, height: 1))
    }

    @Test func aPictureRequestCarriesTheTokenAndDoesNotWaitLong() throws {
        let url = try #require(URL(string: "https://homeassistant.invalid:8123/api/camera_proxy/camera.front_door"))

        let request = WatchCameraStream.pictureRequest(url: url, token: "token")

        #expect(request.url == url)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer token")
        #expect(request.value(forHTTPHeaderField: "User-Agent") == HomeAssistantAPI.userAgent)
        #expect(request.timeoutInterval == 8)
    }

    @Test func aPictureIsReadFromTheAnswer() throws {
        let png = try #require(
            UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2)).image { context in
                UIColor.red.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
            }.pngData()
        )

        let picture = try WatchCameraStream.picture(from: png, statusCode: 200, cameraEntityId: "camera.front_door")

        #expect(picture.size.width / picture.size.height == 2)
    }

    @Test func anAnswerThatIsNoPictureIsAnError() {
        #expect(throws: WatchCameraStream.StreamError.noPicture) {
            try WatchCameraStream.picture(from: Data("nothing".utf8), statusCode: 200, cameraEntityId: "camera.x")
        }
    }

    /// The words the camera notification on the iPhone has for the same refusals.
    @Test func aRefusedPictureSaysWhy() {
        func refused(_ statusCode: Int) -> WatchCameraStream.StreamError {
            .pictureRefused(statusCode: statusCode, cameraEntityId: "camera.front_door")
        }
        let strings = L10n.Extensions.NotificationContent.Error.Request.self

        #expect(throws: refused(404)) {
            try WatchCameraStream.picture(from: Data(), statusCode: 404, cameraEntityId: "camera.front_door")
        }
        #expect(refused(401).errorDescription == strings.authFailed)
        #expect(refused(403).errorDescription == strings.authFailed)
        #expect(refused(404).errorDescription == strings.entityNotFound("camera.front_door"))
        #expect(refused(500).errorDescription == strings.other(500))
    }

    /// The watch asks no more of the camera than the server's own MJPEG proxy would, and one lost
    /// picture is not an error.
    @Test func picturesAreAskedForAtTheProxysPace() {
        #expect(WatchCameraStream.pictureInterval == 0.5)
        #expect(WatchCameraStream.failureLimit > 1)
    }

    // MARK: - HLS

    @Test func theStartedStreamResolvesToItsPlaylist() throws {
        let url = try WatchCameraStream.hlsURL(
            for: response(hlsPath: "/api/hls/token/master_playlist.m3u8"),
            baseURL: baseURL
        )

        #expect(url.absoluteString == "https://homeassistant.invalid:8123/api/hls/token/master_playlist.m3u8")
    }

    /// How the server answers for a camera that does not stream, or streams over WebRTC alone.
    @Test func aCameraWithoutAnHLSStreamHasNoPlaylist() throws {
        let withoutPath = try response(hlsPath: nil)
        let withEmptyPath = try response(hlsPath: "")

        #expect(throws: WatchCameraStream.StreamError.noHLSAvailable) {
            try WatchCameraStream.hlsURL(for: withoutPath, baseURL: baseURL)
        }
        #expect(throws: WatchCameraStream.StreamError.noHLSAvailable) {
            try WatchCameraStream.hlsURL(for: withEmptyPath, baseURL: baseURL)
        }
    }

    /// The watch downloads such a stream itself, so the playlist is the same as for any other server.
    @Test mutating func aServerBehindAClientCertificateIsPlayedOverHLSToo() throws {
        connection.clientCertificate = ClientCertificate(
            keychainIdentifier: "identifier",
            displayName: "A Certificate"
        )
        let started = try response(hlsPath: "/api/hls/token/master_playlist.m3u8")

        let url = try WatchCameraStream.hlsURL(for: started, baseURL: baseURL)

        #expect(url.absoluteString == "https://homeassistant.invalid:8123/api/hls/token/master_playlist.m3u8")
        #expect(CameraHLSStream.needsCustomLoading(url: url, connection: connection))
    }

    /// The words the camera notification on the iPhone has for the same failures.
    @Test(arguments: [
        WatchCameraStream.StreamError.noHLSAvailable,
        .hlsNeverStarted,
        .hlsStalled,
    ])
    func everyHLSFailureReadsAsHLSUnavailable(error: WatchCameraStream.StreamError) {
        #expect(error.errorDescription == L10n.Extensions.NotificationContent.Error.Request.hlsUnavailable)
    }

    @Test func anAnswerThatIsNoPictureReadsAsNoStream() {
        #expect(WatchCameraStream.StreamError.noPicture.errorDescription == L10n.CameraPlayer.Errors.noStreamAvailable)
    }

    // MARK: - How the stream is drawn

    /// A wide camera on a tall watch: covering the screen cuts its sides off, showing all of it
    /// leaves bars above and below.
    @Test func aStreamCoversTheScreenOrShowsWhole() {
        let video = CGSize(width: 1920, height: 1080)
        let screen = CGSize(width: 208, height: 248)

        let filled = WatchCameraStream.size(of: video, in: screen, fills: true)
        let fitted = WatchCameraStream.size(of: video, in: screen, fills: false)

        #expect(filled.height == 248)
        #expect(abs(filled.width - 248 * 16 / 9) < 0.001)
        #expect(fitted.width == 208)
        #expect(abs(fitted.height - 208 * 9 / 16) < 0.001)
    }

    @Test func aStreamWithoutASizeYetTakesTheScreen() {
        let screen = CGSize(width: 208, height: 248)

        #expect(WatchCameraStream.size(of: .zero, in: screen, fills: true) == screen)
        #expect(WatchCameraStream.size(of: CGSize(width: 16, height: 9), in: .zero, fills: false) == .zero)
    }

    // MARK: - Details of the error screen

    @Test func theDetailsListWhatEachMethodSaidInTheOrderTheyWereTried() {
        let details = WatchCameraStream.failureDetails([
            WatchCameraStream.StreamError.hlsStalled,
            WatchCameraStream.StreamError.noPicture,
        ])

        #expect(details == [
            L10n.Extensions.NotificationContent.Error.Request.hlsUnavailable,
            L10n.CameraPlayer.Errors.noStreamAvailable,
        ].joined(separator: "\n\n"))
    }

    /// An error with nothing to say but its type and a number is not shown to anyone.
    @Test func anErrorThatDoesNotExplainItselfReadsAsNoStream() {
        struct Unexplained: Error {}

        #expect(WatchCameraStream.failureDetails([Unexplained()]) == L10n.CameraPlayer.Errors.noStreamAvailable)
    }

    /// Both methods fail the same way when the watch has no URL for the server. It is said once,
    /// with where to fix it.
    @Test func aServerWithoutAURLIsExplainedOnceWithWhereToFixIt() {
        let noURL = ServerConnectionError.noActiveURL("Home")

        let details = WatchCameraStream.failureDetails([noURL, noURL])

        #expect(details == [
            noURL.localizedDescription,
            L10n.Watch.Home.Run.Error.noActiveUrlHint,
        ].joined(separator: "\n\n"))
    }

    @Test func nothingTriedLeavesNothingToDetail() {
        #expect(WatchCameraStream.failureDetails([]).isEmpty)
    }

    /// A stream that has to be started first takes about 20 seconds to play, so anything close to
    /// that would give up on cameras that work.
    @Test func theHLSPlayerIsGivenTimeToStart() {
        #expect(WatchCameraStream.hlsStartupTimeout >= 40)
    }

    /// A stream that already played has segments to resume from, so a stall is noticed sooner than
    /// a slow start, but not before the player's own recovery had its turns.
    @Test func aStalledStreamIsGivenUpOnSoonerThanOneThatNeverStarted() {
        #expect(WatchCameraStream.hlsStallTimeout < WatchCameraStream.hlsStartupTimeout)
        #expect(WatchCameraStream.hlsStallTimeout >= 10)
    }
}
