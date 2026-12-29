import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The Apps pages' hidden intents: what a call is sent with and how long it is waited for, and
/// that nothing but the pages' own calls leaves through them.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct AppsAppIntentTests {
    @Test func theIntentsAreNotOfferedInShortcuts() {
        #expect(!AppsAppIntent.isDiscoverable)
        #expect(!AppsRESTAppIntent.isDiscoverable)
        #expect(AppsAppIntent.command == .supervisorAPI)
        #expect(AppsAppIntent.command.rawValue == "supervisor/api")
        #expect(AppsAppIntent.longTimeout == 600)
    }

    @Test func aCallIsSentWithItsFieldsAndWaitedForAsLongAsItMayTake() throws {
        let read = try AppsAppIntent.request(dataJSON: #"{"endpoint":"/addons/core_ssh/info","method":"get"}"#)
        #expect(read.timeout == nil)
        #expect(NSDictionary(dictionary: read.fields) == ["endpoint": "/addons/core_ssh/info", "method": "get"])

        let start = try AppsAppIntent.request(
            dataJSON: #"{"endpoint":"/addons/core_ssh/start","method":"post","timeout":null}"#
        )
        #expect(start.timeout == AppsAppIntent.longTimeout)
        #expect(start.fields["timeout"] is NSNull)

        let option = try AppsAppIntent.request(
            dataJSON: #"{"endpoint":"/addons/core_ssh/options","method":"post","data":{"watchdog":false}}"#
        )
        #expect(option.timeout == nil)
        #expect((option.fields["data"] as? [String: Any])?["watchdog"] as? Bool == false)
    }

    @Test(arguments: [
        "", "[]", "null", "{}", #"{"endpoint":"/host/reboot","method":"post"}"#,
        #"{"endpoint":"/addons/core_ssh/info","method":"post"}"#,
        #"{"endpoint":"/addons/../info","method":"get"}"#,
        #"{"endpoint":"/addons/core_ssh/options","method":"post","data":{"hostname":"x"}}"#,
        #"{"endpoint":"/addons/core_ssh/options","method":"post","data":{"network":{"80/tcp":99999}}}"#,
        #"{"endpoint":"/addons/core_ssh/uninstall","method":"post"}"#,
        #"{"endpoint":"/backups/abc/restore/full","method":"post","timeout":null}"#,
        #"{"endpoint":"/store/repositories","method":"delete"}"#,
        #"{"endpoint":"/docker/registries","method":"post","data":{"https://ghcr.io":{"username":"a","password":"b"}}}"#,
        #"{"endpoint":"/docker/registries/..","method":"delete"}"#,
    ])
    func whatIsNotThePagesIsRefusedAndNothingIsSent(dataJSON: String) async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        #expect(throws: ShortcutAppIntentError.self) {
            try AppsAppIntent.request(dataJSON: dataJSON)
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AppsAppIntent(serverId: stub.server.identifier.rawValue, dataJSON: dataJSON).perform()
        }
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func aCallGoesOutAsTheSupervisorsCommand() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(HAData(value: ["state": "started"])) })
        let reply = try await AppsAppIntent(
            serverId: stub.server.identifier.rawValue,
            dataJSON: #"{"endpoint":"/addons/core_ssh/info","method":"get"}"#
        ).perform().value
        #expect(HADashboardValue(jsonText: reply) == ["state": "started"])
        #expect(stub.sentCommands == ["supervisor/api"])
        let sent = try #require(stub.connection.sent.last)
        #expect(NSDictionary(dictionary: sent.data) == ["endpoint": "/addons/core_ssh/info", "method": "get"])
        // A reading is asked again when the connection comes back; a change is sent once.
        #expect(sent.shouldRetry)

        _ = try await AppsAppIntent(
            serverId: stub.server.identifier.rawValue,
            dataJSON: #"{"endpoint":"/addons/core_ssh/stop","method":"post","timeout":null}"#
        ).perform().value
        let stop = try #require(stub.connection.sent.last)
        #expect(!stop.shouldRetry)
        #expect(stop.data["timeout"] is NSNull)
    }

    @Test func aPathTheRESTIntentDoesNotReadIsRefused() async {
        #expect(
            (try? AppsRESTAppIntent.components(path: "hassio/addons/core_ssh/changelog"))
                == ["hassio", "addons", "core_ssh", "changelog"]
        )
        #expect(
            (try? AppsRESTAppIntent.components(path: "hassio/addons/core_ssh/documentation"))
                == ["hassio", "addons", "core_ssh", "documentation"]
        )
        for path in ["hassio/addons/core_ssh/logs", "hassio/addons/../changelog", "error_log", "states"] {
            #expect(throws: ShortcutAppIntentError.self) {
                try AppsRESTAppIntent.components(path: path)
            }
            await #expect(throws: ShortcutAppIntentError.self) {
                try await AppsRESTAppIntent(serverId: "none", path: path).perform()
            }
        }
    }
}
