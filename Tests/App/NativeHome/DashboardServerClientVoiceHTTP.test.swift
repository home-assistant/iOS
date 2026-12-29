import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// What the voice assistants' and Home Assistant Cloud's pages send over the server's REST API: a sentence
/// for an engine to speak, answered with where its audio is served, signing in to Cloud and out of it, and
/// what the server said of what it refused.
///
/// `.sharedState`: HTTP stubs are process-wide, and the server and its API are installed per test.
@Suite(.sharedState)
@MainActor
struct DashboardServerClientVoiceHTTPTests {
    private static let host = "a5-dashboard-voice.example.com"
    private static let path = "/api/tts_get_url"

    private func install() -> DashboardTestServer {
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://\(Self.host):8123"), for: .external)
        return DashboardTestServer.install(serverInfo: info)
    }

    private func withStub(
        at path: String = path,
        _ response: @escaping (URLRequest) -> HTTPStubsResponse,
        _ body: () async throws -> Void
    ) async rethrows {
        let descriptor = stub(condition: isHost(Self.host) && isPath(path), response: response)
        defer { HTTPStubs.removeStub(descriptor) }
        try await body()
    }

    @Test func aSentenceIsPostedWithItsEngineLanguageAndVoice() async throws {
        let stub = install()
        var method: String?
        var contentType: String?
        var body: [String: Any]?
        let answer = [
            "url": "http://\(Self.host):8123/api/tts_proxy/abc_en-us_0_tts.piper.mp3",
            "path": "/api/tts_proxy/abc_en-us_0_tts.piper.mp3",
        ]
        try await withStub({ request in
            method = request.httpMethod
            contentType = request.value(forHTTPHeaderField: "Content-Type")
            body = (request.httpBody ?? request.ohhttpStubs_httpBody)
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            return HTTPStubsResponse(jsonObject: answer, statusCode: 200, headers: nil)
        }) {
            let reply = try await stub.client.voice(
                .textToSpeechURL(platform: "tts.piper", message: "Hello there", language: "en_US", voice: "amy")
            ).get()
            #expect(reply["path"]?.stringValue == "/api/tts_proxy/abc_en-us_0_tts.piper.mp3")
            #expect(reply["url"]?.stringValue == answer["url"])
        }
        #expect(method == "POST")
        #expect(contentType == "application/json")
        let sent = try #require(body)
        #expect(NSDictionary(dictionary: sent) == NSDictionary(dictionary: [
            "platform": "tts.piper", "message": "Hello there", "language": "en_US", "options": ["voice": "amy"],
        ]))
        // Nothing of it goes over the WebSocket.
        #expect(stub.sentCommands.isEmpty)
    }

    /// What is not said is not sent: the engine then speaks in its own language and voice.
    @Test func aSentenceIsPostedWithoutWhatIsNotSaid() async throws {
        let stub = install()
        var body: [String: Any]?
        try await withStub({ request in
            body = (request.httpBody ?? request.ohhttpStubs_httpBody)
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            return HTTPStubsResponse(
                jsonObject: ["url": "x", "path": "/api/tts_proxy/x.mp3"],
                statusCode: 200,
                headers: nil
            )
        }) {
            _ = try await stub.client.voice(
                .textToSpeechURL(platform: "tts.piper", message: "Hello", language: nil, voice: nil)
            ).get()
        }
        let sent = try #require(body)
        #expect(NSDictionary(dictionary: sent) == NSDictionary(dictionary: [
            "platform": "tts.piper", "message": "Hello", "options": [String: Any](),
        ]))
    }

    @Test func whatTheServerSaysOfASentenceItRefusedIsWhatThePageShows() async {
        let stub = install()
        await withStub({ _ in
            HTTPStubsResponse(jsonObject: ["message": "Provider tts.gone not found"], statusCode: 400, headers: nil)
        }) {
            let result = await stub.client.voice(
                .textToSpeechURL(platform: "tts.gone", message: "Hello", language: nil, voice: nil)
            )
            #expect(result == .failure(DashboardPanelError(message: "Provider tts.gone not found")))
        }
    }

    // MARK: - Home Assistant Cloud

    @Test func signingOutOfCloudIsPostedWithNothing() async throws {
        let stub = install()
        var method: String?
        var body: [String: Any]?
        try await withStub(at: "/api/cloud/logout", { request in
            method = request.httpMethod
            body = Self.body(of: request)
            return HTTPStubsResponse(jsonObject: ["message": "ok"], statusCode: 200, headers: nil)
        }) {
            let reply = try await stub.client.voice(.cloudLogout).get()
            #expect(reply["message"] == "ok")
        }
        #expect(method == "POST")
        #expect(body?.isEmpty == true)
        #expect(stub.sentCommands.isEmpty)
    }

    /// Each of the account's forms is posted to its own path with what was typed, and nothing of it goes
    /// over the WebSocket.
    @Test func eachAccountFormIsPostedWithItsFields() async throws {
        let stub = install()
        for request in VoiceServerRequest.cloudAccountSamples {
            let path = try #require(request.path)
            var method: String?
            var body: [String: Any]?
            try await withStub(at: "/api/\(path)", { sent in
                method = sent.httpMethod
                body = Self.body(of: sent)
                return HTTPStubsResponse(jsonObject: ["success": true], statusCode: 200, headers: nil)
            }) {
                let reply = try await stub.client.cloudAccount(request).get()
                #expect(reply["success"] == true)
            }
            #expect(method == "POST", "\(path)")
            #expect(body.map(NSDictionary.init(dictionary:)) == request.sentFields, "\(path)")
        }
        #expect(stub.sentCommands.isEmpty)
    }

    /// The forms act on the code: a second factor is asked for, an account connected elsewhere is taken over.
    @Test(arguments: [
        (Int32(401), "mfarequired", "MFA required."), (401, "notauthorized", "Incorrect username or password."),
        (409, "alreadyconnectederror", "Already connected"), (400, "usernotconfirmed", "Email not confirmed."),
    ])
    func aRefusedSignInKeepsTheServersCodeAndWords(status: Int32, code: String, message: String) async {
        let stub = install()
        await withStub(at: "/api/cloud/login", { _ in
            HTTPStubsResponse(jsonObject: ["code": code, "message": message], statusCode: status, headers: nil)
        }) {
            let result = await stub.client.cloudAccount(
                .cloudLogin(email: "a@example.com", password: "wrong", checksConnection: true)
            )
            #expect(result == .failure(VoiceServerError(code: code, message: message)))
        }
    }

    @Test func aRefusalWithNoCodeHasNone() {
        let plain = HomeAssistantRESTError.unacceptableStatus(code: 401, body: "401: Unauthorized")
        #expect(DashboardServerClient.cloudAccountError(plain).code == nil)
        #expect(DashboardServerClient.cloudAccountError(URLError(.timedOut)).code == nil)
    }

    /// What is none of the account's forms is not posted from there.
    @Test func nothingButAFormIsPostedAsOne() async {
        let stub = install()
        var wasAsked = false
        let descriptor = HTTPStubs.stubRequests(passingTest: { $0.url?.host == Self.host }, withStubResponse: { _ in
            wasAsked = true
            return HTTPStubsResponse(jsonObject: ["success": true], statusCode: 200, headers: nil)
        })
        defer { HTTPStubs.removeStub(descriptor) }
        for request in [VoiceServerRequest.cloudLogout, .cloudStatus, .syncGoogleEntities, .cloudSupportPackage] {
            let answer = await stub.client.cloudAccount(request)
            #expect(answer == .failure(VoiceServerError()))
        }
        #expect(!wasAsked)
        #expect(stub.sentCommands.isEmpty)
    }

    private static func body(of request: URLRequest) -> [String: Any]? {
        (request.httpBody ?? request.ohhttpStubs_httpBody)
            .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
    }

    /// The account's forms are not sent from the pages' intent, a password least of all, and what no page
    /// sends is not sent at all.
    @Test func noPasswordIsPostedFromTheIntent() async {
        let stub = install()
        var wasAsked = false
        let descriptor = HTTPStubs.stubRequests(passingTest: { $0.url?.host == Self.host }, withStubResponse: { _ in
            wasAsked = true
            return HTTPStubsResponse(jsonObject: ["success": true], statusCode: 200, headers: nil)
        })
        defer { HTTPStubs.removeStub(descriptor) }
        let others = VoiceServerRequest.notSentSamples.filter { $0.command == nil }
        for request in VoiceServerRequest.cloudAccountSamples + others {
            let result = await stub.client.voice(request)
            #expect(result == .failure(DashboardPanelError(message: nil)), "\(request.path ?? "")")
        }
        #expect(!wasAsked)
        #expect(stub.sentCommands.isEmpty)
    }
}
