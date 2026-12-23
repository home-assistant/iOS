import Foundation
import HAKit
@testable import HomeAssistant
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// What a dashboard fetches over HTTP rather than the WebSocket: the server's log file, the check
/// of its configuration, and pictures, signed in only when they are the server's own.
///
/// `.sharedState`: HTTP stubs are process-wide, and the server and its API are installed per test.
@Suite(.sharedState)
@MainActor
struct DashboardServerClientHTTPTests {
    private static let host = "a3-dashboard-http.example.com"
    private static let pictureHost = "a3-dashboard-pictures.example.com"

    private func install() -> DashboardTestServer {
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://\(Self.host):8123"), for: .external)
        return DashboardTestServer.install(serverInfo: info)
    }

    private func withStub(
        host: String = Self.host,
        _ path: String,
        _ response: @escaping (URLRequest) -> HTTPStubsResponse,
        _ body: () async throws -> Void
    ) async rethrows {
        let descriptor = stub(condition: isHost(host) && isPath(path), response: response)
        defer { HTTPStubs.removeStub(descriptor) }
        try await body()
    }

    // MARK: - System

    @Test func theLogFileIsItsText() async throws {
        let stub = install()
        try await withStub("/api/error_log", { _ in
            HTTPStubsResponse(data: Data("2026-12-21 ERROR boom".utf8), statusCode: 200, headers: nil)
        }) {
            let log = try await stub.client.system(.errorLog).get()
            #expect(log == .string("2026-12-21 ERROR boom"))
        }
    }

    @Test func aLogFileTheServerRefusedSaysWhatWentWrong() async {
        let stub = install()
        await withStub("/api/error_log", { _ in
            HTTPStubsResponse(data: Data(), statusCode: 500, headers: nil)
        }) {
            let result = await stub.client.system(.errorLog)
            #expect((try? result.get()) == nil)
        }
    }

    @Test func theConfigurationIsCheckedByPostingToTheServer() async throws {
        let stub = install()
        var method: String?
        try await withStub("/api/config/core/check_config", { request in
            method = request.httpMethod
            return HTTPStubsResponse(jsonObject: ["result": "valid", "errors": NSNull()], statusCode: 200, headers: nil)
        }) {
            let result = try await stub.client.system(.checkConfiguration).get()
            #expect(result == ["result": "valid", "errors": .null])
        }
        #expect(method == "POST")
    }

    @Test func aCheckThatIsNotJSONIsNull() async throws {
        let stub = install()
        try await withStub("/api/config/core/check_config", { _ in
            HTTPStubsResponse(data: Data("<html>".utf8), statusCode: 200, headers: nil)
        }) {
            try await #expect(stub.client.system(.checkConfiguration).get() == .null)
        }
    }

    @Test func aCheckTheServerRefusedSaysWhatWentWrong() async {
        let stub = install()
        await withStub("/api/config/core/check_config", { _ in
            HTTPStubsResponse(data: Data(), statusCode: 401, headers: nil)
        }) {
            let result = await stub.client.system(.checkConfiguration)
            #expect((try? result.get()) == nil)
        }
    }

    // MARK: - Pictures

    @Test func aCamerasFrameIsFetchedFromItsProxy() async throws {
        let stub = install()
        var authorization: String?
        try await withStub("/api/camera_proxy/camera.door", { request in
            authorization = request.value(forHTTPHeaderField: "Authorization")
            return HTTPStubsResponse(data: Data([1, 2, 3]), statusCode: 200, headers: nil)
        }) {
            let data = await stub.client.imageData(for: .camera(entityId: "camera.door"))
            #expect(data == Data([1, 2, 3]))
        }
        #expect(authorization?.hasPrefix("Bearer ") == true)
    }

    @Test func aPictureAtAPathOfTheServerIsFetchedSignedIn() async throws {
        let stub = install()
        try await withStub("/api/image/serve/abc/512x512", { _ in
            HTTPStubsResponse(data: Data([4]), statusCode: 200, headers: nil)
        }) {
            let data = await stub.client.imageData(for: .serverPath("/api/image/serve/abc/512x512"))
            #expect(data == Data([4]))
        }
    }

    @Test func aPictureOnAnotherSiteIsFetchedWithoutTheServersCredentials() async throws {
        let stub = install()
        var authorization: String?
        try await withStub(host: Self.pictureHost, "/cat.png", { request in
            authorization = request.value(forHTTPHeaderField: "Authorization")
            return HTTPStubsResponse(data: Data([5]), statusCode: 200, headers: nil)
        }) {
            let data = await stub.client.imageData(for: .serverPath("https://\(Self.pictureHost)/cat.png"))
            #expect(data == Data([5]))
        }
        #expect(authorization == nil)
    }

    @Test func aPictureAnotherSiteRefusedIsNone() async {
        let stub = install()
        await withStub(host: Self.pictureHost, "/missing.png", { _ in
            HTTPStubsResponse(data: Data(), statusCode: 404, headers: nil)
        }) {
            await #expect(stub.client.imageData(for: .serverPath("https://\(Self.pictureHost)/missing.png")) == nil)
        }
    }

    @Test func aPictureWithoutACameraOrAPathIsRefused() async throws {
        let stub = install()
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AppIntentServerAPI.picture(on: stub.server, cameraEntityId: nil, path: nil)
        }
    }

    @Test func noPictureComesFromAServerThatCannotBeReached() async {
        let server = DashboardTestServer.installUnreachable()
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AppIntentServerAPI.picture(on: server, cameraEntityId: "camera.door", path: nil)
        }
        await #expect(DashboardServerClient(server: server).imageData(for: .camera(entityId: "camera.door")) == nil)
    }
}
