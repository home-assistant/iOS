import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the system's pages ask of the server over the WebSocket: each request goes out as its own
/// command with its own fields, nulls included, once when it changes something, and comes back as
/// the server's reply or as its error's code and words. What they follow comes back as a stream.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientSystemPagesTests {
    @Test func everyRequestIsSentAsItsCommandWithItsFields() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["command": request.type.command]))
        })
        for request in SystemPagesServerRequest.webSocketSamples {
            guard case let .webSocket(name) = request.call.transport else {
                continue
            }
            let reply = try await stub.client.systemPages(request).get()
            #expect(reply["command"] == .string(name), "\(request.call.key)")
            let sent = try #require(stub.connection.sent.last)
            #expect(sent.type.command == name)
            // Field for field, a `null` among them.
            let fields = try #require(request.sentFields)
            #expect(NSDictionary(dictionary: sent.data) == NSDictionary(dictionary: fields), "\(request.call.key)")
            // A change is sent once: it is not sent again when the connection comes back.
            if name != DashboardServerCommand.signPath.rawValue {
                #expect(sent.shouldRetry == !request.changesServer, "\(request.call.key)")
            }
        }
        #expect(stub.sentCommands.count == SystemPagesServerRequest.webSocketSamples.count)
    }

    /// The nulls the pages send on purpose reach the server as nulls.
    @Test func aNullIsSentAsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })

        _ = await stub.client.systemPages(.rebootHost)
        let reboot = try #require(stub.sentData(.supervisorAPI))
        #expect(reboot["timeout"] is NSNull)
        #expect(reboot["endpoint"] as? String == "/host/reboot")

        _ = await stub.client.systemPages(.saveNetworkURLs(external: "https://example.org", internal: nil))
        let urls = try #require(stub.sentData(.updateCoreConfiguration))
        #expect(urls["internal_url"] is NSNull)
        #expect(urls["external_url"] as? String == "https://example.org")

        _ = await stub.client.systemPages(.saveHTTPConfig(nil))
        let http = try #require(stub.sentData(.configureHTTP))
        #expect(http["config"] is NSNull)

        _ = await stub.client.systemPages(.updateEntityIdFormat(nil))
        let format = try #require(stub.sentData(.updateEntityRegistrySettings))
        #expect(format["entity_id_parts"] is NSNull)

        _ = await stub.client.systemPages(
            .updateStatisticsMetadata(statisticId: "sensor.energy", unit: nil, unitClass: nil)
        )
        let metadata = try #require(stub.sentData(.updateStatisticsMetadata))
        #expect(metadata["unit_of_measurement"] is NSNull)
        #expect(metadata["unit_class"] is NSNull)
    }

    @Test func aRequestTheServerAnswersNothingToIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let reply = try await stub.client.systemPages(.deleteBackup(id: "abc123")).get()
        #expect(reply == .null)
    }

    /// The pages act on the code: a wrong key, a backup that cannot be decrypted, a server
    /// without the command.
    @Test(arguments: ["password_incorrect", "decrypt_not_supported", "unknown_command", "not_found"])
    func aRefusedRequestComesBackWithTheServersCodeAndWords(code: String) async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: code, message: "The server said no")))
        })
        let result = await stub.client.systemPages(
            .canDecryptBackupOnDownload(id: "abc123", agentId: "backup.local", password: "KEY-1234")
        )
        #expect(result == .failure(SystemPagesServerError(code: code, message: "The server said no")))
    }

    @Test func anyOtherFailureSaysWhatWentWrongWithoutACode() {
        let timedOut = ShortcutAppIntentError(L10n.AppIntents.Error.timedOut(30))
        let error = DashboardServerClient.systemPagesError(timedOut)
        #expect(error.code == nil)
        #expect(error.message == timedOut.localizedDescription)

        let rest = DashboardServerClient.systemPagesError(
            HomeAssistantRESTError.unacceptableStatus(code: 404, body: #"{"message":"Entity not found."}"#)
        )
        #expect(rest == SystemPagesServerError(code: "404", message: "Entity not found."))
        let plain = DashboardServerClient.systemPagesError(
            HomeAssistantRESTError.unacceptableStatus(code: 502, body: "Bad Gateway")
        )
        #expect(plain.code == "502")
        #expect(plain.message?.isEmpty == false)
    }

    @Test func ofARefusedSecretOnlyTheCommandIsLogged() {
        let refusal = HAError.external(.init(
            code: "invalid_format",
            message: "expected str for dictionary value @ data['password']. Got 'KEY-1234-secret'"
        ))
        for command in SystemPagesAppIntent.secretCommands {
            let line = DashboardServerClient.systemPagesFailureLog(command, error: refusal)
            #expect(line == "Dashboard: \(command.rawValue) failed")
            #expect(!line.contains("KEY-1234"))
        }
        let line = DashboardServerClient.systemPagesFailureLog(.deleteBackup, error: refusal)
        #expect(line.hasPrefix("Dashboard: backup/delete failed: "))
    }

    // MARK: - What the pages follow

    @Test func everySubscriptionIsStartedByItsNameWithItsFields() throws {
        let expected: [(SystemPagesSubscription, DashboardServerSubscription)] = [
            (.backupEvents, .backupEvents), (.integrationLog(integration: "zha"), .integrationLog),
            (.systemHealth, .systemHealth), (.systemStatus, .systemStatus), (.dhcpDiscovery, .dhcpDiscovery),
            (.ssdpDiscovery, .ssdpDiscovery), (.zeroconfDiscovery, .zeroconfDiscovery),
        ]
        for (subscription, kind) in expected {
            let start = try #require(DashboardServerClient.systemPagesSubscription(subscription.call))
            #expect(start.subscription == kind)
            #expect(start.subscription.rawValue == subscription.call.key)
        }
        #expect(Set(expected.map(\.1)) == DashboardServerClient.systemPagesSubscriptions)
        let followed = SystemPagesSubscription.integrationLog(integration: "zha")
        let log = try #require(DashboardServerClient.systemPagesSubscription(followed.call))
        #expect(log.data["integration"] as? String == "zha")
        let followedHealth = SystemPagesSubscription.systemHealth
        let health = try #require(DashboardServerClient.systemPagesSubscription(followedHealth.call))
        #expect(health.data.isEmpty)
    }

    @Test func whatIsNoneOfThePagesIsNeitherSentNorFollowed() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let result = await stub.client.systemPages(SystemPagesServerCall.read("not/a_command"))
        #expect(result == .failure(SystemPagesServerError()))
        #expect(stub.sentCommands.isEmpty)
        #expect(DashboardServerClient.systemPagesSubscription(.read("not/a_command")) == nil)
        #expect(DashboardServerClient.systemPagesSubscription(.get("/api/error_log")) == nil)
    }

    @Test func aSubscriptionsMessagesComeBackAsAStream() async throws {
        let stub = DashboardTestServer.install(events: [
            "system_log/subscribe_raw": [["lines": ["one"]], ["lines": ["two"]]],
        ])
        var messages: [HADashboardValue] = []
        for await message in stub.client.systemPagesEvents(.integrationLog(integration: "zha")) {
            messages.append(message)
            if messages.count == 2 {
                break
            }
        }
        #expect(messages == [["lines": ["one"]], ["lines": ["two"]]])
        let request = try #require(stub.connection.subscriptions.first)
        #expect(request.type.command == "system_log/subscribe_raw")
        #expect(request.data["integration"] as? String == "zha")
    }

    @Test func aSubscriptionTheServerRefusesEndsTheStream() async {
        let stub = DashboardTestServer.install()
        var messages: [HADashboardValue] = []
        for await message in stub.client.systemPagesEvents(.dhcpDiscovery) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
    }

    @Test func nothingIsFollowedOnAServerThatCannotBeReached() async {
        let server = DashboardTestServer.installUnreachable()
        var messages: [HADashboardValue] = []
        for await message in DashboardServerClient(server: server).systemPagesEvents(.backupEvents) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
    }
}
