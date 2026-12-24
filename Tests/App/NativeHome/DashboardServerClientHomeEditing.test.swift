import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the editors around the home dashboard ask of the server: each request goes out as its own
/// command with its own fields, once when it changes something, and comes back as the server's
/// reply or as what the server said went wrong.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientHomeEditingTests {
    @Test func everyRequestIsSentAsItsCommandWithItsFields() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["command": request.type.command]))
        })
        for request in HomeEditingServerRequest.samples {
            let reply = try await stub.client.homeEditing(request).get()
            #expect(reply["command"] == .string(request.command), "\(request.command)")
            let sent = try #require(stub.connection.sent.last)
            #expect(sent.type.command == request.command)
            let fields = try #require(request.sentFields)
            #expect(NSDictionary(dictionary: sent.data) == NSDictionary(dictionary: fields), "\(request.command)")
            // A change is sent once: it is not sent again when the connection comes back.
            #expect(sent.shouldRetry == !request.changesServer, "\(request.command)")
        }
        #expect(stub.sentCommands.count == HomeEditingServerRequest.samples.count)
    }

    /// The home's settings reach the server exactly as the editor made them.
    @Test func theHomesSettingsAreSavedWhole() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        var editor = HomeEditor(config: ["welcome_banner_dismissed": true, "favorite_entities": ["light.desk"]])
        editor.showsWelcomeMessage = false
        editor.setSummary(.weather, isShown: false)

        let reply = try await stub.client.homeEditing(.saveSystemData(.home, editor.savedConfig)).get()

        #expect(reply == .null)
        let sent = try #require(stub.sentData(.setFrontendSystemData))
        #expect(sent["key"] as? String == "home")
        let value = try #require(sent["value"] as? [String: Any])
        #expect(Set(value.keys) == [
            "welcome_banner_dismissed", "favorite_entities", "hide_welcome_message", "shortcuts",
        ])
        #expect(value["hide_welcome_message"] as? Bool == true)
        #expect(value["favorite_entities"] as? [String] == ["light.desk"])
        let shortcuts = try #require(value["shortcuts"] as? [[String: Any]])
        #expect(shortcuts.count == 7)
        #expect(NSDictionary(dictionary: shortcuts[5]) == ["type": "summary", "key": "weather", "hidden": true])
        #expect(NSDictionary(dictionary: shortcuts[0]) == ["type": "summary", "key": "light"])
    }

    @Test func whatNoEditorSavesIsNotSent() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        for request in HomeEditingServerRequest.unsentSamples {
            let result = await stub.client.homeEditing(request)
            #expect((try? result.get()) == nil, "\(request.command)")
        }
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func aRefusalComesBackInTheServersWords() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "unauthorized", message: "Unauthorized")))
        })
        let result = await stub.client.homeEditing(.saveSystemData(.home, [:]))
        #expect(result == .failure(DashboardPanelError(message: "Unauthorized")))
    }
}
