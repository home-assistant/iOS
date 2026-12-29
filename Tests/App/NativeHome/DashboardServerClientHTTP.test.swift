import Foundation
import HADashboardKit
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

    // MARK: - The system's pages

    @Test func theSystemPagesLogFileIsItsText() async throws {
        let stub = install()
        try await withStub("/api/error_log", { _ in
            HTTPStubsResponse(data: Data("2026-12-22 ERROR boom".utf8), statusCode: 200, headers: nil)
        }) {
            let log = try await stub.client.systemPages(.errorLog).get()
            #expect(log == .string("2026-12-22 ERROR boom"))
        }
    }

    @Test func aSupervisorsLogIsAskedForItsLastLines() async throws {
        let stub = install()
        var query: String?
        try await withStub("/api/hassio/addons/core_ssh/logs/boots/-1", { request in
            query = request.url?.query
            return HTTPStubsResponse(data: Data("line".utf8), statusCode: 200, headers: nil)
        }) {
            let log = try await stub.client.systemPages(.supervisorLog(provider: "core_ssh", lines: 500, boot: -1))
                .get()
            #expect(log == .string("line"))
        }
        #expect(query == "lines=500")
    }

    @Test func aStateIsSetByPostingItWithItsAttributes() async throws {
        let stub = install()
        var method: String?
        var body: [String: Any]?
        try await withStub("/api/states/sensor.outside", { request in
            method = request.httpMethod
            body = (request.httpBody ?? request.ohhttpStubs_httpBody)
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            return HTTPStubsResponse(
                jsonObject: ["entity_id": "sensor.outside", "state": "21"],
                statusCode: 200,
                headers: nil
            )
        }) {
            let reply = try await stub.client.systemPages(
                .setState(entityId: "sensor.outside", state: "21", attributes: ["unit_of_measurement": "°C"])
            ).get()
            #expect(reply["state"] == "21")
        }
        #expect(method == "POST")
        #expect(body?["state"] as? String == "21")
        #expect((body?["attributes"] as? [String: Any])?["unit_of_measurement"] as? String == "°C")
    }

    @Test func aRefusedRESTRequestComesBackWithItsStatusAndTheServersWords() async {
        let stub = install()
        await withStub("/api/states/sensor.outside", { _ in
            HTTPStubsResponse(jsonObject: ["message": "Invalid state specified."], statusCode: 400, headers: nil)
        }) {
            let result = await stub.client.systemPages(.setState(
                entityId: "sensor.outside",
                state: "21",
                attributes: [:]
            ))
            #expect(result == .failure(SystemPagesServerError(code: "400", message: "Invalid state specified.")))
        }
    }

    /// A path the pages do not write is not sent at all: the intent refuses it.
    @Test func aBackupIsUploadedAsTheFileOfAFormToItsLocations() async throws {
        let stub = install()
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).tar")
        try Data("a backup".utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        var sent: URLRequest?
        try await withStub("/api/backup/upload", { request in
            sent = request
            return HTTPStubsResponse(jsonObject: ["backup_id": "abc123"], statusCode: 201, headers: nil)
        }) {
            let upload = BackupUpload(file: file, agentIds: ["backup.local", "onedrive.Tom+Kim"])
            let reply = try await stub.client.systemPages(.uploadBackup(upload)).get()
            #expect(reply["backup_id"] == "abc123")
        }
        #expect(sent?.httpMethod == "POST")
        #expect(sent?.url?.query == "agent_id=backup.local&agent_id=onedrive.Tom%2BKim")
        #expect(sent?.value(forHTTPHeaderField: "Content-Type")?.hasPrefix("multipart/form-data; boundary=") == true)
    }

    @Test func aStateOfSomethingThatIsNoEntityIsNotSent() async {
        let stub = install()
        let result = await stub.client.systemPages(.setState(entityId: "../config", state: "x", attributes: [:]))
        guard case let .failure(error) = result else {
            Issue.record("Expected a refusal, got \(result)")
            return
        }
        #expect(error.code == nil)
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

    // MARK: - Data entry flows

    @Test func aFlowIsStartedByPostingItsHandlerWithTheFrontendsAddress() async throws {
        let stub = install()
        var method: String?
        var body: [String: Any]?
        var frontendBase: String?
        try await withStub("/api/config/config_entries/flow", { request in
            method = request.httpMethod
            frontendBase = request.value(forHTTPHeaderField: "HA-Frontend-Base")
            body = (request.httpBody ?? request.ohhttpStubs_httpBody)
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            return HTTPStubsResponse(
                jsonObject: ["type": "form", "flow_id": "f1", "handler": "hue", "step_id": "init"],
                statusCode: 200,
                headers: nil
            )
        }) {
            let step = try await stub.client.dataEntryFlow(
                .create(type: .configFlow, body: ["handler": "hue"]),
                language: "en"
            ).get()
            #expect(step["flow_id"] == "f1")
        }
        #expect(method == "POST")
        #expect(body?["handler"] as? String == "hue")
        #expect(frontendBase == "http://\(Self.host):8123")
    }

    @Test func aFlowIsStoppedByDeletingIt() async throws {
        let stub = install()
        var method: String?
        try await withStub("/api/repairs/issues/fix/r1", { request in
            method = request.httpMethod
            return HTTPStubsResponse(data: Data(), statusCode: 200, headers: nil)
        }) {
            try await #expect(
                stub.client.dataEntryFlow(.delete(type: .repairFlow, flowId: "r1"), language: "en")
                    .get() == .null
            )
        }
        #expect(method == "DELETE")
    }

    @Test func aRefusedFlowSaysWhatTheServerSaid() async {
        let stub = install()
        await withStub("/api/config/config_entries/flow", { _ in
            HTTPStubsResponse(jsonObject: ["message": "Invalid handler specified"], statusCode: 400, headers: nil)
        }) {
            let result = await stub.client.dataEntryFlow(
                .create(type: .configFlow, body: ["handler": "x"]),
                language: "en"
            )
            #expect(result == .failure(DashboardPanelError(message: "Invalid handler specified")))
        }
    }

    // MARK: - Registries

    @Test func anEntryIsReloadedByPostingToItsPath() async throws {
        let stub = install()
        var method: String?
        var body: Data?
        try await withStub("/api/config/config_entries/entry/01JENTRY/reload", { request in
            method = request.httpMethod
            body = request.httpBody ?? request.ohhttpStubs_httpBody
            return HTTPStubsResponse(jsonObject: ["require_restart": false], statusCode: 200, headers: nil)
        }) {
            let reply = try await stub.client.registries(.reloadConfigEntry(entryId: "01JENTRY")).get()
            #expect(reply == ["require_restart": false])
        }
        #expect(method == "POST")
        #expect(body?.isEmpty != false)
    }

    @Test func anEntryIsDeletedAtItsPath() async throws {
        let stub = install()
        var method: String?
        try await withStub("/api/config/config_entries/entry/01JENTRY", { request in
            method = request.httpMethod
            return HTTPStubsResponse(jsonObject: ["require_restart": false], statusCode: 200, headers: nil)
        }) {
            let reply = try await stub.client.registries(.deleteConfigEntry(entryId: "01JENTRY")).get()
            #expect(reply == ["require_restart": false])
        }
        #expect(method == "DELETE")
    }

    @Test func aPictureIsUploadedAsTheFileOfAForm() async throws {
        let stub = install()
        let picture = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A])
        var contentType: String?
        var body: Data?
        var authorization: String?
        try await withStub("/api/image/upload", { request in
            contentType = request.value(forHTTPHeaderField: "Content-Type")
            authorization = request.value(forHTTPHeaderField: "Authorization")
            body = request.httpBody ?? request.ohhttpStubs_httpBody
            return HTTPStubsResponse(jsonObject: ["id": "abc", "name": "picture.png"], statusCode: 200, headers: nil)
        }) {
            let reply = try await stub.client.registries(
                .uploadImage(data: picture, fileName: "picture.png", contentType: "image/png")
            ).get()
            #expect(reply["id"] == "abc")
        }
        let type = try #require(contentType)
        #expect(type.hasPrefix("multipart/form-data; boundary="))
        #expect(authorization?.hasPrefix("Bearer ") == true)
        let boundary = String(type.dropFirst("multipart/form-data; boundary=".count))
        let sent = try #require(body)
        let head = "--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"picture.png\"\r\n"
            + "Content-Type: image/png\r\n\r\n"
        #expect(sent == Data(head.utf8) + picture + Data("\r\n--\(boundary)--\r\n".utf8))
    }

    @Test func aPictureOfAKindTheServerDoesNotTakeIsNotSent() async {
        let stub = install()
        var asked = false
        await withStub("/api/image/upload", { _ in
            asked = true
            return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: nil)
        }) {
            let result = await stub.client.registries(
                .uploadImage(data: Data([1, 2, 3]), fileName: "picture.svg", contentType: "image/svg+xml")
            )
            #expect((try? result.get()) == nil)
        }
        #expect(!asked)
    }

    @Test func aRefusedEntrySaysWhatTheServerSaid() async {
        let stub = install()
        await withStub("/api/config/config_entries/entry/01JENTRY", { _ in
            HTTPStubsResponse(jsonObject: ["message": "Invalid entry specified"], statusCode: 404, headers: nil)
        }) {
            let result = await stub.client.registries(.deleteConfigEntry(entryId: "01JENTRY"))
            #expect(result == .failure(DashboardPanelError(message: "Invalid entry specified")))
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
