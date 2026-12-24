import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// What the automation, script and scene editors send over the server's REST API: a stored
/// configuration read, written whole and deleted at its own path, and what the server said of one
/// it refused.
///
/// `.sharedState`: HTTP stubs are process-wide, and the server and its API are installed per test.
@Suite(.sharedState)
@MainActor
struct DashboardServerClientAutomationsHTTPTests {
    private static let host = "a4-dashboard-automations.example.com"

    private func install() -> DashboardTestServer {
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://\(Self.host):8123"), for: .external)
        return DashboardTestServer.install(serverInfo: info)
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

    @Test(arguments: ConfigAutomationKind.allCases)
    func aConfigurationIsReadFromItsPath(kind: ConfigAutomationKind) async throws {
        let stub = install()
        var method: String?
        var hadBody = false
        try await withStub("/api/config/\(kind.rawValue)/config/1700000000001", { request in
            method = request.httpMethod
            hadBody = (request.httpBody ?? request.ohhttpStubs_httpBody)?.isEmpty == false
            return HTTPStubsResponse(
                jsonObject: ["id": "1700000000001", "alias": "Morning"],
                statusCode: 200,
                headers: nil
            )
        }) {
            let config = try await stub.client.automations(.config(kind: kind, id: "1700000000001")).get()
            #expect(config == ["id": "1700000000001", "alias": "Morning"])
        }
        #expect(method == "GET")
        #expect(!hadBody)
        // Nothing of it goes over the WebSocket.
        #expect(stub.sentCommands.isEmpty)
    }

    /// The whole configuration is the body, a field the editor cleared among it.
    @Test func aConfigurationIsWrittenWholeAsTheEditorHoldsIt() async throws {
        let stub = install()
        var method: String?
        var contentType: String?
        var body: [String: Any]?
        // Spelled out: a dictionary literal of the kit's values leaves a `null` out.
        let config = HADashboardValue.object([
            "alias": "Morning",
            "description": .null,
            "mode": "single",
            "triggers": [["trigger": "time", "at": "07:00:00"]],
            "actions": [["action": "light.turn_on", "data": ["brightness": 120, "transition": 2.5]]],
        ])
        try await withStub("/api/config/automation/config/1700000000001", { request in
            method = request.httpMethod
            contentType = request.value(forHTTPHeaderField: "Content-Type")
            body = (request.httpBody ?? request.ohhttpStubs_httpBody)
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            return HTTPStubsResponse(jsonObject: ["result": "ok"], statusCode: 200, headers: nil)
        }) {
            let reply = try await stub.client.automations(.save(kind: .automation, id: "1700000000001", config: config))
                .get()
            #expect(reply == ["result": "ok"])
        }
        #expect(method == "POST")
        #expect(contentType == "application/json")
        let sent = try #require(body)
        #expect(NSDictionary(dictionary: sent) == NSDictionary(dictionary: [
            "alias": "Morning",
            "description": NSNull(),
            "mode": "single",
            "triggers": [["trigger": "time", "at": "07:00:00"]],
            "actions": [["action": "light.turn_on", "data": ["brightness": 120, "transition": 2.5]]],
        ]))
    }

    @Test func aConfigurationIsDeletedAtItsPath() async throws {
        let stub = install()
        var method: String?
        try await withStub("/api/config/scene/config/1700000000002", { request in
            method = request.httpMethod
            return HTTPStubsResponse(jsonObject: ["result": "ok"], statusCode: 200, headers: nil)
        }) {
            let reply = try await stub.client.automations(.delete(kind: .scene, id: "1700000000002")).get()
            #expect(reply == ["result": "ok"])
        }
        #expect(method == "DELETE")
    }

    @Test func anAnswerWithNothingInItIsNull() async throws {
        let stub = install()
        try await withStub("/api/config/script/config/good_night", { _ in
            HTTPStubsResponse(data: Data(), statusCode: 200, headers: nil)
        }) {
            let reply = try await stub.client.automations(.delete(kind: .script, id: "good_night")).get()
            #expect(reply == .null)
        }
    }

    /// What the server says of a configuration it refused is what the editor shows.
    @Test func aRefusedConfigurationSaysWhatTheServerSaid() async {
        let stub = install()
        let message = "Message malformed: extra keys not allowed @ data['triggerz']"
        await withStub("/api/config/automation/config/1700000000001", { _ in
            HTTPStubsResponse(jsonObject: ["message": message], statusCode: 400, headers: nil)
        }) {
            let result = await stub.client.automations(
                .save(kind: .automation, id: "1700000000001", config: ["triggerz": []])
            )
            #expect(result == .failure(DashboardPanelError(message: message)))
        }
    }

    @Test func aConfigurationThatIsNotThereFails() async {
        let stub = install()
        await withStub("/api/config/script/config/missing", { _ in
            HTTPStubsResponse(jsonObject: ["message": "Resource not found"], statusCode: 404, headers: nil)
        }) {
            let result = await stub.client.automations(.config(kind: .script, id: "missing"))
            #expect(result == .failure(DashboardPanelError(message: "Resource not found")))
        }
    }

    /// A configuration that cannot be written as JSON is not written as an empty one.
    @Test func aConfigurationThatIsNotJSONIsNotWritten() async {
        let stub = install()
        var wasAsked = false
        await withStub("/api/config/automation/config/1700000000001", { _ in
            wasAsked = true
            return HTTPStubsResponse(jsonObject: ["result": "ok"], statusCode: 200, headers: nil)
        }) {
            let config = HADashboardValue.object(["alias": "Morning", "max": .number(.nan)])
            let result = await stub.client.automations(.save(kind: .automation, id: "1700000000001", config: config))
            #expect((try? result.get()) == nil)
        }
        #expect(!wasAsked)
    }

    /// An id that would not stay one component of the path is refused before anything is sent.
    @Test func anIdThatLeavesItsPathIsNotSent() async {
        let stub = install()
        let result = await stub.client.automations(.delete(kind: .automation, id: "a/../../core/check_config"))
        #expect((try? result.get()) == nil)
        #expect(stub.sentCommands.isEmpty)
    }
}
