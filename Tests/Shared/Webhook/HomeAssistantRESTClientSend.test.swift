import Foundation
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// `HomeAssistantRESTClient.send` end to end against OHHTTPStubs: URL building, the bearer token,
/// JSON bodies and status handling. Stubs are process-wide, so the suite serializes.
@Suite(.sharedState)
struct HomeAssistantRESTClientSendTests {
    private static let host = "a6-restclient.example.com"

    /// A fresh server (and so a fresh token manager) for each use: a 401 invalidates the token,
    /// and refreshing it would go to the network.
    private var server: Server {
        Server.fake { info in
            info.connection.set(address: URL(string: "http://\(Self.host):8123")!, for: .external)
        }
    }

    private func withStub(
        _ path: String,
        _ response: @escaping (URLRequest) -> HTTPStubsResponse,
        _ body: () async throws -> Void
    ) async rethrows {
        let descriptor = stub(condition: isHost(Self.host) && isPath(path), response: response)
        defer { HTTPStubs.removeStub(descriptor) }
        try await body()
    }

    @Test func aTokenThatCannotBeRefreshedFailsTheRequest() async throws {
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "http://\(Self.host):8123")!, for: .external)
            info.token.expiration = Date(timeIntervalSince1970: 0)
        }
        var reachedTheAPI = false
        try await withStub("/auth/token", { _ in
            HTTPStubsResponse(jsonObject: ["error": "invalid_grant"], statusCode: 400, headers: nil)
        }) {
            try await withStub("/api/states", { _ in
                reachedTheAPI = true
                return HTTPStubsResponse(jsonObject: [], statusCode: 200, headers: nil)
            }) {
                await #expect(throws: (any Error).self) {
                    try await HomeAssistantRESTClient.sendForJSON(server: server, path: ["states"])
                }
            }
        }
        #expect(reachedTheAPI == false)
    }

    @Test func getReturnsTheBodyWithTheBearerToken() async throws {
        var authorization: String?
        try await withStub("/api/states/light.kitchen", { request in
            authorization = request.value(forHTTPHeaderField: "Authorization")
            return HTTPStubsResponse(jsonObject: ["state": "on"], statusCode: 200, headers: nil)
        }) {
            let json = try await HomeAssistantRESTClient.sendForJSON(server: server, path: ["states", "light.kitchen"])
            #expect((json as? [String: Any])?["state"] as? String == "on")
        }
        #expect(authorization == "Bearer FakeAccessToken")
    }

    @Test func postSendsAJSONBodyAndQuery() async throws {
        var sentBody: [String: Any]?
        var sentQuery: String?
        try await withStub("/api/services/light/turn_on", { request in
            sentBody = request.ohhttpStubs_httpBody
                .flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [String: Any]
            sentQuery = request.url?.query
            return HTTPStubsResponse(data: Data("[]".utf8), statusCode: 200, headers: nil)
        }) {
            let data = try await HomeAssistantRESTClient.send(
                server: server,
                method: .post,
                path: ["services", "light", "turn_on"],
                query: [URLQueryItem(name: "return_response", value: nil)],
                body: ["entity_id": "light.kitchen"]
            )
            #expect(data == Data("[]".utf8))
        }
        #expect(sentBody?["entity_id"] as? String == "light.kitchen")
        #expect(sentQuery == "return_response")
    }

    // MARK: - Uploading a file of the device

    private func withFile(_ body: (URL) async throws -> Void) async throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).tar")
        try Data("a backup".utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        try await body(file)
    }

    @Test func aFileOfTheDeviceIsUploadedAsAForm() async throws {
        var sent: URLRequest?
        try await withFile { file in
            try await withStub("/api/backup/upload", { request in
                sent = request
                return HTTPStubsResponse(data: Data("done".utf8), statusCode: 201, headers: nil)
            }) {
                let data = try await HomeAssistantRESTClient.upload(
                    .init(file: file, fileName: "night.tar", contentType: "application/x-tar"),
                    server: server,
                    path: ["backup", "upload"],
                    query: [URLQueryItem(name: "agent_id", value: "backup.local")],
                    timeout: 5
                )
                #expect(data == Data("done".utf8))
            }
        }
        #expect(sent?.httpMethod == "POST")
        #expect(sent?.url?.query == "agent_id=backup.local")
        #expect(sent?.value(forHTTPHeaderField: "Authorization") == "Bearer FakeAccessToken")
        let contentType = try #require(sent?.value(forHTTPHeaderField: "Content-Type"))
        let boundary = try #require(contentType.components(separatedBy: "boundary=").last)
        #expect(contentType == HomeAssistantRESTClient.FormFile.contentType(boundary: boundary))
        // The form was written to a file of its own, which is gone again.
        let form = FileManager.default.temporaryDirectory.appendingPathComponent(boundary)
        #expect(!FileManager.default.fileExists(atPath: form.path))
    }

    @Test func aRefusedUploadThrows() async throws {
        try await withFile { file in
            await withStub("/api/backup/upload", { _ in
                HTTPStubsResponse(data: Data("nope".utf8), statusCode: 500, headers: nil)
            }) {
                await #expect(throws: HomeAssistantRESTError.self) {
                    try await HomeAssistantRESTClient.upload(
                        .init(file: file, fileName: "night.tar", contentType: "application/x-tar"),
                        server: server,
                        path: ["backup", "upload"],
                        timeout: 5
                    )
                }
            }
        }
    }

    @Test func aFileThatIsGoneIsNotUploaded() async {
        var reachedTheAPI = false
        await withStub("/api/backup/upload", { _ in
            reachedTheAPI = true
            return HTTPStubsResponse(data: Data(), statusCode: 200, headers: nil)
        }) {
            await #expect(throws: (any Error).self) {
                try await HomeAssistantRESTClient.upload(
                    .init(
                        file: URL(fileURLWithPath: "/nowhere/night.tar"),
                        fileName: "night.tar",
                        contentType: "application/x-tar"
                    ),
                    server: server,
                    path: ["backup", "upload"],
                    timeout: 5
                )
            }
        }
        #expect(!reachedTheAPI)
    }

    /// The form is the same as the one of a file in memory, however many parts it is copied in.
    @Test(arguments: [
        0,
        1,
        HomeAssistantRESTClient.FormUpload.chunkSize,
        HomeAssistantRESTClient.FormUpload.chunkSize + 7,
    ])
    func aFilesFormIsTheSameAsOneInMemory(size: Int) async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let data = Data((0 ..< size).map { UInt8(truncatingIfNeeded: $0) })
        let file = folder.appendingPathComponent("night.tar")
        let form = folder.appendingPathComponent("form")
        try data.write(to: file)
        try await HomeAssistantRESTClient.FormUpload(file: file, fileName: "a\"b.tar", contentType: "application/x-tar")
            .writeMultipartBody(boundary: "B", to: form)
        let inMemory = HomeAssistantRESTClient.FormFile(
            data: data,
            fileName: "a\"b.tar",
            contentType: "application/x-tar"
        )
        let written = try Data(contentsOf: form)
        #expect(written == inMemory.multipartBody(boundary: "B"))
    }

    /// What a server is sent, byte by byte: the form's head, the file and the closing boundary.
    @Test func theWholeFormReachesTheServer() async throws {
        let data = Data((0 ..< HomeAssistantRESTClient.FormUpload.chunkSize + 7).map { UInt8(truncatingIfNeeded: $0) })
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try data.write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        let receiver = try LoopbackHTTPReceiver()
        defer { receiver.stop() }
        let address = try await receiver.start()
        let server = Server.fake { info in
            info.connection.set(address: address, for: .external)
        }

        let answer = try await HomeAssistantRESTClient.upload(
            .init(file: file, fileName: "night.tar", contentType: "application/x-tar"),
            server: server,
            path: ["backup", "upload"],
            timeout: 10
        )

        #expect(answer == Data(LoopbackHTTPReceiver.answer.utf8))
        let received = try #require(receiver.received)
        #expect(received.head.hasPrefix("POST /api/backup/upload HTTP/1.1"))
        let boundary = try #require(
            received.head.components(separatedBy: "boundary=").last?.components(separatedBy: "\r\n").first
        )
        let form = HomeAssistantRESTClient.FormFile(
            data: data,
            fileName: "night.tar",
            contentType: "application/x-tar"
        )
        let isWhole = received.body == form.multipartBody(boundary: boundary)
        #expect(isWhole)
    }

    @Test func aFileThatDoesNotFitTwiceIsRefusedBeforeItIsCopied() throws {
        let require = HomeAssistantRESTClient.FormUpload.requireStorage
        #expect(throws: CocoaError(.fileWriteOutOfSpace)) { try require(11, 10) }
        #expect(throws: CocoaError(.fileWriteOutOfSpace)) { try require(1, 0) }
        try require(10, 10)
        // What the system doesn't say is not held against the file.
        try require(nil, 1)
        try require(10, nil)
    }

    /// The form is a little larger than its file: with room for the file alone, nothing is written.
    @Test func theFormAroundTheFileCountsAsWell() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let data = Data("backup".utf8)
        let file = folder.appendingPathComponent("night.tar")
        let form = folder.appendingPathComponent("form")
        try data.write(to: file)
        let upload = HomeAssistantRESTClient.FormUpload(
            file: file,
            fileName: "night.tar",
            contentType: "application/x-tar"
        )
        let whole = HomeAssistantRESTClient.FormFile(
            data: data,
            fileName: "night.tar",
            contentType: "application/x-tar"
        ).multipartBody(boundary: "B")

        for available in [data.count, whole.count - 1] {
            await #expect(throws: CocoaError(.fileWriteOutOfSpace)) {
                try await upload.writeMultipartBody(boundary: "B", to: form, availableStorage: Int64(available))
            }
            #expect(!FileManager.default.fileExists(atPath: form.path))
        }

        try await upload.writeMultipartBody(boundary: "B", to: form, availableStorage: Int64(whole.count))
        let written = try Data(contentsOf: form)
        #expect(written == whole)
    }

    // MARK: - Refusals

    @Test func unacceptableStatusesThrowWithTheBody() async {
        await withStub("/api/states", { _ in
            HTTPStubsResponse(data: Data("nope".utf8), statusCode: 401, headers: nil)
        }) {
            await #expect(throws: HomeAssistantRESTError.self) {
                try await HomeAssistantRESTClient.send(server: server, path: ["states"])
            }
        }
        await withStub("/api/states", { _ in
            HTTPStubsResponse(data: Data(), statusCode: 500, headers: nil)
        }) {
            await #expect(throws: HomeAssistantRESTError.self) {
                try await HomeAssistantRESTClient.sendForJSON(server: server, path: ["states"])
            }
        }
    }

    /// A 401 with a `code` is an endpoint's own refusal (a wrong password of Home Assistant Cloud's) where the
    /// caller says so: the token is kept, and the next request is sent with it. Any other 401 invalidates it.
    @Test(arguments: [
        (#"{"code":"notauthorized"}"#, true, true), (#"{"code":"notauthorized"}"#, false, false),
        ("401: Unauthorized", true, false), (#"{"message":"no"}"#, true, false),
    ])
    func aRefusalWithACodeKeepsTheTokenWhenAsked(answer: String, keeps: Bool, isKept: Bool) async {
        let server = server
        var refreshes = 0
        var requests = 0
        await withStub("/auth/token", { _ in
            refreshes += 1
            return HTTPStubsResponse(jsonObject: ["error": "invalid_grant"], statusCode: 400, headers: nil)
        }) {
            await withStub("/api/cloud/login", { _ in
                requests += 1
                return HTTPStubsResponse(data: Data(answer.utf8), statusCode: 401, headers: nil)
            }) {
                for _ in 0 ..< 2 {
                    await #expect(throws: (any Error).self) {
                        try await HomeAssistantRESTClient.send(
                            server: server,
                            method: .post,
                            path: ["cloud", "login"],
                            keepsTokenWhenRefusedWithCode: keeps
                        )
                    }
                }
            }
        }
        #expect(requests == (isKept ? 2 : 1))
        #expect((refreshes == 0) == isKept)
    }

    @Test func aRefusalsCodeIsReadFromItsJSONOnly() {
        #expect(HomeAssistantRESTClient.refusalCode(in: Data(#"{"code":"mfarequired"}"#.utf8)) == "mfarequired")
        for body in ["", "401: Unauthorized", "[]", #"{"code":1}"#, #"{"message":"no"}"#] {
            #expect(HomeAssistantRESTClient.refusalCode(in: Data(body.utf8)) == nil, "\(body)")
        }
    }

    @Test func aServerWithoutAnyURLFailsUpFront() async {
        let unreachable = Server.fake { info in
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .internal)
        }
        await #expect(throws: (any Error).self) {
            try await HomeAssistantRESTClient.send(server: unreachable, path: ["states"])
        }
    }
}
