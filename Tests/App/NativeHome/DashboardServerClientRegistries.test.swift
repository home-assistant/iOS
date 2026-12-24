import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the registries' editors ask of the server over the WebSocket: each request goes out as
/// its own command with its own fields, once when it changes something, and comes back as the
/// server's reply or what it said went wrong.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientRegistriesTests {
    @Test func everyRequestIsSentAsItsCommandWithItsFields() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["command": request.type.command]))
        })
        for request in RegistriesServerRequest.webSocketSamples {
            let name = try #require(request.command)
            let reply = try await stub.client.registries(request).get()
            #expect(reply["command"] == .string(name))
            let sent = try #require(stub.connection.sent.last)
            #expect(sent.type.command == name)
            // Field for field, a `null` that clears something among them.
            let fields = try #require(
                request.data.jsonText?.data(using: .utf8)
                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? NSDictionary }
            )
            #expect(NSDictionary(dictionary: sent.data) == fields, "\(name)")
            // A change is sent once: it is not sent again when the connection comes back.
            #expect(sent.shouldRetry == !request.changesServer, "\(name)")
        }
        #expect(stub.sentCommands.count == RegistriesServerRequest.webSocketSamples.count)
    }

    /// Enabling an entry is disabling it by nobody: the `null` is what says so.
    @Test func aFieldClearedIsSentAsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        _ = await stub.client.registries(.enableConfigEntry(entryId: "e"))
        let sent = try #require(stub.sentData(.disableConfigEntry))
        #expect(sent["disabled_by"] is NSNull)
        #expect(sent["entry_id"] as? String == "e")
    }

    @Test func aRequestTheServerAnswersNothingToIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        try await #expect(stub.client.registries(.deleteLabel(labelId: "l")).get() == .null)
    }

    @Test func aRefusedRequestSaysWhatTheServerSaid() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "invalid_format", message: "Name is already in use")))
        })
        let result = await stub.client.registries(.createLabel(values: ["name": "Night"]))
        guard case let .failure(error) = result else {
            Issue.record("Expected a failure, got \(result)")
            return
        }
        #expect(error.message?.contains("Name is already in use") == true)
    }

    @Test func ofARefusedSecretOnlyTheCommandIsLogged() {
        let refusal = HAError.external(.init(
            code: "invalid_format",
            message: "expected str for dictionary value @ data['password']. Got 'hunter2-password'"
        ))
        for command in RegistriesAppIntent.secretCommands {
            let line = DashboardServerClient.registriesFailureLog(command, error: refusal)
            #expect(line == "Dashboard: \(command.rawValue) failed")
            #expect(!line.contains("hunter2"))
        }
        let line = DashboardServerClient.registriesFailureLog(.createLabel, error: refusal)
        #expect(line.hasPrefix("Dashboard: config/label_registry/create failed: "))
    }
}
