import Alamofire
import Foundation
import OHHTTPStubs
import OHHTTPStubsSwift
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The Alamofire-backed REST helpers of `HomeAssistantAPI`, answered by OHHTTPStubs. Stubs are
/// process-wide, so the suite serializes with other shared-state tests and removes its own stubs.
@Suite(.sharedState)
struct HomeAssistantAPIRESTRequestsTests {
    private static let host = "a6-rest.example.com"

    private func makeAPI(version: Version? = nil) -> HomeAssistantAPI {
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "http://\(Self.host):8123")!, for: .external)
            if let version {
                info.version = version
            }
        }
        return HomeAssistantAPI(server: server)
    }

    private func withStub(
        path: String,
        _ response: @escaping (URLRequest) -> HTTPStubsResponse,
        _ body: () async throws -> Void
    ) async rethrows {
        let descriptor = stub(condition: isHost(Self.host) && isPath(path), response: response)
        defer { HTTPStubs.removeStub(descriptor) }
        try await body()
    }

    private func json(_ object: Any, status: Int32 = 200) -> HTTPStubsResponse {
        HTTPStubsResponse(jsonObject: object, statusCode: status, headers: ["Content-Type": "application/json"])
    }

    @Test func stringRequestReturnsTheBodyOrTheFailure() async throws {
        let api = makeAPI()
        try await withStub(path: "/api/text", { _ in
            HTTPStubsResponse(data: Data("hello".utf8), statusCode: 200, headers: ["Content-Type": "text/plain"])
        }) {
            let promise: Promise<String> = api.request(path: "text", callingFunctionName: "test")
            let body = try await promise.asyncValue()
            #expect(body == "hello")
        }
        await withStub(path: "/api/text", { _ in HTTPStubsResponse(data: Data(), statusCode: 500, headers: nil) }) {
            let promise: Promise<String> = api.request(path: "text", callingFunctionName: "test", method: .post)
            await #expect(throws: (any Error).self) { try await promise.asyncValue() }
        }
    }

    @Test func mappableRequestsDecodeObjectsAndArrays() async throws {
        let api = makeAPI()
        try await withStub(path: "/api/camera", { _ in json(["hls_path": "/hls", "mjpeg_path": "/mjpeg"]) }) {
            let promise: Promise<StreamCameraResponse> = api.request(path: "camera", callingFunctionName: "test")
            let response = try await promise.asyncValue()
            #expect(response.hlsPath == "/hls")
        }
        try await withStub(path: "/api/cameras", { _ in json([["hls_path": "/a"], ["mjpeg_path": "/b"]]) }) {
            let promise: Promise<[StreamCameraResponse]> = api.request(path: "cameras", callingFunctionName: "test")
            let responses = try await promise.asyncValue()
            #expect(responses.count == 2)
        }
    }

    @Test func logbookEntriesAreDecoded() async throws {
        let api = makeAPI()
        try await withStub(path: "/api/logbook", { _ in
            json([
                [
                    "entity_id": "light.kitchen",
                    "when": "2026-04-23T10:00:00.123+0000",
                    "domain": "light",
                    "message": "turned on",
                    "state": "on",
                    "name": "Kitchen",
                    "icon": "mdi:lightbulb",
                ],
                ["entity_id": "sun.sun", "when": "2026-04-23T11:00:00.000+0000"],
            ])
        }) {
            let entries = try await api.GetLogbook().asyncValue()
            #expect(entries.map(\.entityId) == ["light.kitchen", "sun.sun"])
            let kitchen = try #require(entries.first)
            #expect(abs(kitchen.when.timeIntervalSince1970 - 1_776_938_400.123) < 0.001)
            #expect(kitchen.domain == "light")
            #expect(kitchen.message == "turned on")
            #expect(kitchen.state == "on")
            #expect(kitchen.name == "Kitchen")
            #expect(kitchen.iconName == "mdi:lightbulb")
            #expect(entries.last?.domain == nil)
        }
    }

    @Test func requestsWithoutAURLToReachTheServerFail() async throws {
        let server = Server.fake { info in
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .internal)
        }
        let api = HomeAssistantAPI(server: server)

        let string: Promise<String> = api.request(path: "a", callingFunctionName: "t")
        await #expect(throws: ServerConnectionError.self) { try await string.asyncValue() }
        let object: Promise<StreamCameraResponse> = api.request(path: "a", callingFunctionName: "t")
        await #expect(throws: ServerConnectionError.self) { try await object.asyncValue() }
        let array: Promise<[StreamCameraResponse]> = api.request(path: "a", callingFunctionName: "t")
        await #expect(throws: ServerConnectionError.self) { try await array.asyncValue() }
        let explicit: Promise<HomeAssistantAPI.PushActionInfo> = api.requestImmutable(
            path: "a",
            callingFunctionName: "t"
        )
        await #expect(throws: ServerConnectionError.self) { try await explicit.asyncValue() }
        await #expect(throws: ServerConnectionError.self) {
            try await api.getCameraSnapshot(cameraEntityID: "camera.door").asyncValue()
        }
        await #expect(throws: ServerConnectionError.self) {
            try await api.DownloadDataAt(url: URL(string: "/local/a.png")!, needsAuth: true).asyncValue()
        }
    }

    @Test func immutableMappableRequestsDecodeOrReject() async throws {
        let api = makeAPI()
        try await withStub(path: "/api/action", { _ in json(["identifier": "OK", "category": "ALARM"]) }) {
            let immutable: Promise<HomeAssistantAPI.PushActionInfo> = api.requestImmutable(
                path: "action",
                callingFunctionName: "t"
            )
            let info = try await immutable.asyncValue()
            #expect(info.identifier == "OK")
            #expect(info.category == "ALARM")
        }
        await withStub(path: "/api/action", { _ in json(["unexpected": true]) }) {
            let immutable: Promise<HomeAssistantAPI.PushActionInfo> = api.requestImmutable(
                path: "action",
                callingFunctionName: "t"
            )
            await #expect(throws: (any Error).self) { try await immutable.asyncValue() }
        }
    }

    @Test func mobileAppConfigReadsThePushCategoriesOrDefaults() async throws {
        let api = makeAPI(version: Version(major: 2024, minor: 1, patch: 0))
        try await withStub(path: "/api/ios/config", { _ in json(["push": ["categories": []]]) }) {
            _ = try await api.GetMobileAppConfig().asyncValue()
        }
        try await withStub(path: "/api/ios/config", { _ in json([:], status: 404) }) {
            let config = try await api.GetMobileAppConfig().asyncValue()
            #expect(config.push.categories.isEmpty)
        }
        await withStub(path: "/api/ios/config", { _ in json([:], status: 500) }) {
            await #expect(throws: (any Error).self) { try await api.GetMobileAppConfig().asyncValue() }
        }

        let legacy = makeAPI(version: Version(major: 0, minor: 110, patch: 0))
        try await withStub(path: "/api/ios/push", { _ in json(["categories": []]) }) {
            _ = try await legacy.GetMobileAppConfig().asyncValue()
        }
    }

    @Test func cameraSnapshotDecodesTheImage() async throws {
        let api = makeAPI()
        let png = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }
        try await withStub(path: "/api/camera_proxy/camera.door", { _ in
            HTTPStubsResponse(data: png, statusCode: 200, headers: ["Content-Type": "image/png"])
        }) {
            let image = try await api.getCameraSnapshot(cameraEntityID: "camera.door").asyncValue()
            #expect(image.size.width > 0)
        }
        await withStub(path: "/api/camera_proxy/camera.door", { _ in
            HTTPStubsResponse(data: Data("not an image".utf8), statusCode: 200, headers: nil)
        }) {
            await #expect(throws: (any Error).self) {
                try await api.getCameraSnapshot(cameraEntityID: "camera.door").asyncValue()
            }
        }
        await withStub(path: "/api/camera_proxy/camera.door", { _ in
            HTTPStubsResponse(data: Data(), statusCode: 404, headers: nil)
        }) {
            await #expect(throws: (any Error).self) {
                try await api.getCameraSnapshot(cameraEntityID: "camera.door").asyncValue()
            }
        }
    }

    @Test func downloadsLandInATemporaryFile() async throws {
        let api = makeAPI()
        try await withStub(path: "/media/clip.mp4", { _ in
            HTTPStubsResponse(data: Data([1, 2, 3]), statusCode: 200, headers: nil)
        }) {
            let relative = try #require(URL(string: "media/clip.mp4"))
            let url = try await api.DownloadDataAt(url: relative, needsAuth: true).asyncValue()
            defer { try? FileManager.default.removeItem(at: url) }
            let downloaded = try Data(contentsOf: url)
            #expect(downloaded == Data([1, 2, 3]))
            #expect(url.pathExtension == "mp4")

            let absolute = try #require(URL(string: "http://\(Self.host):8123/media/clip.mp4"))
            let second = try await api.DownloadDataAt(url: absolute, needsAuth: false).asyncValue()
            try? FileManager.default.removeItem(at: second)
        }
        await withStub(
            path: "/media/missing.mp4",
            { _ in HTTPStubsResponse(data: Data(), statusCode: 404, headers: nil) }
        ) {
            let missing = URL(string: "http://\(Self.host):8123/media/missing.mp4")!
            await #expect(throws: (any Error).self) {
                try await api.DownloadDataAt(url: missing, needsAuth: true).asyncValue()
            }
        }
        #expect(api.temporaryDownloadFileURL()?.pathExtension == "")
    }

    @Test func unauthenticatedDownloadsFromTheServerPresentItsClientCertificate() throws {
        let api = makeAPI()

        let serverURL = try #require(URL(string: "http://\(Self.host):8123/api/frigate/clip.mp4"))
        let serverSession = api.downloadSession(for: serverURL, needsAuth: false)
        #expect(serverSession !== HomeAssistantAPI.unauthenticatedManager)
        #expect(serverSession !== api.manager)
        #expect(serverSession.delegate is ClientCertificateSessionDelegate)
        #expect(serverSession.serverTrustManager is CustomServerTrustManager)
        #expect(api.downloadSession(for: serverURL, needsAuth: true) === api.manager)

        let otherPort = try #require(URL(string: "http://\(Self.host):9000/clip.mp4"))
        #expect(api.downloadSession(for: otherPort, needsAuth: false) === HomeAssistantAPI.unauthenticatedManager)

        let thirdParty = try #require(URL(string: "https://images.example.org/clip.mp4"))
        #expect(api.downloadSession(for: thirdParty, needsAuth: false) === HomeAssistantAPI.unauthenticatedManager)
    }

    @Test func unauthenticatedDownloadsKeepTheClientCertificateFromRedirectedHosts() throws {
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "http://\(Self.host):8123")!, for: .external)
            info.connection.clientCertificate = ClientCertificate(
                keychainIdentifier: "missing-redirect-test-identity",
                displayName: "Redirect Test"
            )
        }
        let api = HomeAssistantAPI(server: server)
        let serverURL = try #require(URL(string: "http://\(Self.host):8123/api/frigate/clip.mp4"))
        let download = api.downloadSession(for: serverURL, needsAuth: false).delegate
        let redirect = "redirect.example.org"

        let redirected = challengeDisposition(download, host: redirect, port: 443)
        let otherPort = challengeDisposition(download, host: Self.host, port: 9000)
        let serverHost = challengeDisposition(download, host: Self.host, port: 8123)
        let unscoped = challengeDisposition(api.manager.delegate, host: redirect, port: 443)

        #expect(redirected == .performDefaultHandling)
        #expect(otherPort == .performDefaultHandling)
        #expect(serverHost == .cancelAuthenticationChallenge)
        #expect(unscoped == .cancelAuthenticationChallenge)
    }

    private func challengeDisposition(
        _ delegate: SessionDelegate,
        host: String,
        port: Int
    ) -> URLSession.AuthChallengeDisposition? {
        let session = URLSession(configuration: .ephemeral)
        defer { session.invalidateAndCancel() }
        let task = session.dataTask(with: URL(string: "https://\(host):\(port)/clip.mp4")!)
        let challenge = URLAuthenticationChallenge(
            protectionSpace: URLProtectionSpace(
                host: host,
                port: port,
                protocol: NSURLProtectionSpaceHTTPS,
                realm: nil,
                authenticationMethod: NSURLAuthenticationMethodClientCertificate
            ),
            proposedCredential: nil,
            previousFailureCount: 0,
            failureResponse: nil,
            error: nil,
            sender: ChallengeSender()
        )
        var disposition: URLSession.AuthChallengeDisposition?
        delegate.urlSession(session, task: task, didReceive: challenge) { result, _ in
            disposition = result
        }
        return disposition
    }

    private final class ChallengeSender: NSObject, URLAuthenticationChallengeSender {
        func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
        func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
        func cancel(_ challenge: URLAuthenticationChallenge) {}
    }
}
