import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the integrations' panels ask of the server: each request goes out as its own command with
/// its own fields (a `null` as `null`), an action as `call_service`, once when it changes
/// something, and comes back as the server's reply or what it said went wrong. What starts
/// something on the server is subscribed to once, the rest again after a reconnection, and a
/// subscription is closed when its stream is let go of.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientIntegrationsTests {
    @Test func everyRequestIsSentAsItsCommandWithItsFields() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["command": request.type.command]))
        })
        for request in IntegrationsServerRequest.webSocketSamples {
            let expected = try #require(request.sent)
            let reply = try await stub.client.integrations(request).get()
            #expect(reply["command"] == .string(expected.name))
            let sent = try #require(stub.connection.sent.last)
            #expect(sent.type.command == expected.name)
            // Field for field, as the pages give them.
            #expect(NSDictionary(dictionary: sent.data) == expected.fields, "\(expected.name)")
            // A change is sent once: it is not sent again when the connection comes back.
            if request.changesServer {
                #expect(!sent.shouldRetry, "\(expected.name)")
            }
        }
        #expect(stub.sentCommands.count == IntegrationsServerRequest.webSocketSamples.count)
    }

    @Test func aCommandsTypeIsNotAmongItsFieldsAndAnActionIsACallService() throws {
        let command = try #require(IntegrationsServerRequest.zha(.device(ieee: "00:11")).sent)
        #expect(command.name == "zha/device")
        #expect(command.fields == ["ieee": "00:11"])

        let lock = IntegrationsServerRequest.matter(.clearLockUser(entityId: "lock.front_door", userIndex: 2))
        let action = try #require(lock.sent)
        #expect(action.name == "call_service")
        #expect(action.fields == [
            "domain": "matter", "service": "clear_lock_user", "service_data": ["user_index": 2],
            "target": ["entity_id": "lock.front_door"], "return_response": false,
        ])
        let remove = try #require(IntegrationsServerRequest.zha(.removeDevice(ieee: "00:11")).sent)
        #expect(remove.fields == [
            "domain": "zha", "service": "remove", "service_data": ["ieee": "00:11"], "return_response": false,
        ])
    }

    /// What must say `null` says it: an entry enabled again, a router with no border agent id.
    @Test func aNullIsSentAsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })

        _ = await stub.client.integrations(.bluetooth(.enableConfigEntry(entryId: "01jentry")))
        let enabled = try #require(stub.sentData(.disableConfigEntry))
        #expect(enabled["entry_id"] as? String == "01jentry")
        #expect(enabled["disabled_by"] is NSNull)
        #expect(enabled.count == 2)

        _ = await stub.client.integrations(.thread(.setPreferredBorderAgent(
            datasetId: "01jdataset",
            borderAgentId: nil,
            extendedAddress: "aabb"
        )))
        let agent = try #require(stub.sentData(.threadSetPreferredBorderAgent))
        #expect(agent["border_agent_id"] is NSNull)
        #expect(agent["dataset_id"] as? String == "01jdataset")
        #expect(agent["extended_address"] as? String == "aabb")

        _ = await stub.client.integrations(.zha(.issueCommand(
            ieee: "00:11",
            endpointId: 1,
            clusterId: 6,
            clusterType: "in",
            command: 2,
            commandType: "server",
            parameters: nil
        )))
        // The kit leaves a command's parameters out when it has none, and so does what is sent.
        let issued = try #require(stub.sentData(.callService))
        let data = try #require(issued["service_data"] as? [String: Any])
        #expect(data["params"] == nil)
        #expect(data["command"] as? Int == 2)
    }

    @Test func aPacketIsPublishedAsAScriptOfOneAction() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        _ = await stub.client.integrations(.mqtt(.publish(topic: "a/b", payload: "on", qos: 2, retain: true)))
        let script = try #require(stub.sentData(.executeScript))
        let sequence = try #require(script["sequence"] as? [[String: Any]])
        #expect(sequence.count == 1)
        #expect(sequence.first?["action"] as? String == "mqtt.publish")
        let packet = try #require(sequence.first?["data"] as? [String: Any])
        #expect(packet["topic"] as? String == "a/b")
        #expect(packet["payload"] as? String == "on")
        #expect(packet["qos"] as? Int == 2)
        #expect(packet["retain"] as? Bool == true)
    }

    @Test func aRequestTheServerAnswersNothingToIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let reply = try await stub.client.integrations(.zha(.refreshTopology)).get()
        #expect(reply == .null)
    }

    @Test func aRefusedRequestSaysWhatTheServerSaid() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "not_found", message: "ZHA group 7 not found")))
        })
        let result = await stub.client.integrations(.zha(.group(id: 7)))
        #expect(result == .failure(DashboardPanelError(message: "ZHA group 7 not found")))
    }

    /// A firmware uploaded over REST is no page's, and nothing sends it.
    @Test func whatGoesOverRESTIsNotSent() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        for request in IntegrationsServerRequest.notSentSamples {
            let result = await stub.client.integrations(request)
            #expect(result == .failure(DashboardPanelError(message: nil)), "\(request)")
            #expect(request.sent == nil)
        }
        #expect(stub.sentCommands.isEmpty)
        #expect(DashboardServerClient.integrationsCommand(
            of: .rest(method: .post, path: "/api/zwave_js/firmware/upload/d", body: nil)
        ) == nil)
    }

    @Test func fieldsThatAreNotJSONAreNotSent() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let configuration = HADashboardValue.object(["delay": .number(.infinity)])

        let result = await stub.client.integrations(.zha(.updateConfiguration(configuration)))

        #expect(result == .failure(DashboardPanelError(message: nil)))
        #expect(stub.sentCommands.isEmpty)
    }

    /// The intent itself refuses what is none of the panels', and what a panel's command may not
    /// be sent with.
    @Test func theIntentRefusesWhatIsNotThePanels() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let id = stub.server.identifier.rawValue
        await #expect(throws: ShortcutAppIntentError.self) {
            try await IntegrationsAppIntent(serverId: id, command: .fireEvent, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await IntegrationsAppIntent(serverId: id, command: .zhaDevices, dataJSON: "[]").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await IntegrationsAppIntent(
                serverId: id,
                command: .disableConfigEntry,
                dataJSON: #"{"entry_id":"e","disabled_by":"user"}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await IntegrationsAppIntent(
                serverId: id,
                command: .executeScript,
                dataJSON: #"{"sequence":[{"action":"homeassistant.restart","data":{}}]}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await IntegrationsAppIntent(
                serverId: id,
                command: .callService,
                dataJSON: #"{"domain":"lock","service":"unlock","service_data":{},"return_response":false}"#
            ).perform()
        }
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func theIntentSendsAPanelsCommand() async throws {
        let stub = DashboardTestServer.install(replies: ["otbr/info": ["aabb": ["channel": 15]]])
        let reply = try await IntegrationsAppIntent(
            serverId: stub.server.identifier.rawValue,
            command: .otbrInfo,
            dataJSON: "{}"
        ).perform().value
        #expect(reply == #"{"aabb":{"channel":15}}"#)
    }

    // MARK: - Subscriptions

    @Test func everySubscriptionIsOpenedByItsNameWithItsFields() async throws {
        var names: Set<DashboardServerSubscription> = []
        for subscription in IntegrationsServerSubscription.samples {
            let stub = DashboardTestServer.install(events: [subscription.name: [["event": "one"], ["event": "two"]]])
            var messages: [HADashboardValue] = []
            for await message in stub.client.integrationsEvents(subscription) {
                messages.append(message)
                if messages.count == 2 {
                    break
                }
            }
            #expect(messages == [["event": "one"], ["event": "two"]], "\(subscription.name)")
            let sent = try #require(stub.connection.subscriptions.first)
            #expect(sent.type.command == subscription.name)
            let fields = try #require(subscription.message.data.anyValue as? [String: Any])
            #expect(NSDictionary(dictionary: sent.data) == NSDictionary(dictionary: fields), "\(subscription.name)")
            // What starts something is asked for once; what only follows is followed again after
            // the connection comes back.
            #expect(sent.shouldRetry == !subscription.changesServer, "\(subscription.name)")
            #expect(stub.connection.subscriptions.count == 1)
            let name = try #require(DashboardServerSubscription(rawValue: subscription.name))
            #expect(name.startsOnServer == subscription.changesServer, "\(subscription.name)")
            names.insert(name)
        }
        // And nothing is followed that no panel follows.
        #expect(names == DashboardServerClient.integrationsSubscriptions)
        #expect(names.count == 24)
    }

    @Test func whatStartsSomethingIsKnown() {
        #expect(Set(DashboardServerSubscription.allCases.filter(\.startsOnServer)) == [
            .assistPipelineRun, .zhaPermitJoin, .zhaReconfigure, .zwaveAddNode, .zwaveRemoveNode,
            .zwaveRemoveFailedNode, .zwaveRefreshNodeInfo, .zwaveBackupNVM, .zwaveRestoreNVM,
        ])
        // The app's word is enough to send one once, whatever the kit says of it.
        #expect(DashboardServerClient.isSentOnce(.thread(.discoverRouters), as: .zhaPermitJoin))
        #expect(DashboardServerClient.isSentOnce(.zwaveJS(.removeNode(entryId: "e")), as: .threadRouters))
        #expect(!DashboardServerClient.isSentOnce(.thread(.discoverRouters), as: .threadRouters))
    }

    /// The connection drops while a device is included: the stream ends there, and the inclusion is
    /// not asked for again.
    @Test func whatIsAskedForOnceEndsWhenTheConnectionDrops() async {
        let stub = DashboardTestServer.install(events: ["zwave_js/add_node": [["event": "inclusion started"]]])
        var messages: [HADashboardValue] = []
        for await message in stub.client.integrationsEvents(.zwaveJS(.addNode(entryId: "e"))) {
            messages.append(message)
            stub.connection.state = .disconnected(reason: .disconnected)
            NotificationCenter.default.post(
                name: HAConnectionState.didTransitionToStateNotification,
                object: stub.connection
            )
        }
        #expect(messages == [["event": "inclusion started"]])
        #expect(stub.connection.subscriptions.count == 1)
    }

    /// Of what carries a key or a code, nothing but the name is in the WebSocket's log.
    @Test func whatIsSubscribedToWithAKeyOrACodeIsKnown() {
        #expect(DashboardServerSubscription.unloggedSubscriptions == [.zwaveAddNode, .zwaveRestoreNVM])
        #expect(
            DashboardServerSubscription.unloggedSubscriptions
                .isSubset(of: DashboardServerClient.integrationsSubscriptions)
        )
    }

    @Test func aRefusedSubscriptionFinishes() async {
        let stub = DashboardTestServer.install()
        for subscription in [
            IntegrationsServerSubscription.zha(.permitJoin(duration: 254, ieee: nil)), .thread(.discoverRouters),
        ] {
            var messages: [HADashboardValue] = []
            for await message in stub.client.integrationsEvents(subscription) {
                messages.append(message)
            }
            #expect(messages.isEmpty)
        }
    }

    @Test func nothingIsFollowedOnAServerThatCannotBeReached() async {
        let client = DashboardServerClient(server: DashboardTestServer.installUnreachable())
        var messages: [HADashboardValue] = []
        for await message in client.integrationsEvents(.zwaveJS(.addNode(entryId: "e"))) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
    }

    /// Letting go of the stream closes the subscription on the server: the network is no longer
    /// open to new devices, the inclusion no longer followed.
    @Test(arguments: [
        IntegrationsServerSubscription.zha(.permitJoin(duration: 254, ieee: nil)), .zwaveJS(.addNode(entryId: "e")),
        .mqtt(.topic("home/#", qos: nil)),
    ])
    func aSubscriptionIsClosedWhenItsStreamIsLetGoOf(subscription: IntegrationsServerSubscription) async {
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: .fake())
        Current.servers = servers
        let connection = NativeHomeStubConnection(respond: { _ in .success(.empty) })
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        let client = DashboardServerClient(server: server)

        let reading = Task {
            for await _ in client.integrationsEvents(subscription) {}
        }
        for _ in 0 ..< 200 where connection.subscribedCommands.isEmpty {
            try? await Task.sleep(for: .milliseconds(5))
        }
        #expect(connection.subscribedCommands == [subscription.name])
        #expect(connection.cancelled == 0)

        reading.cancel()
        for _ in 0 ..< 200 where connection.cancelled == 0 {
            try? await Task.sleep(for: .milliseconds(5))
        }
        #expect(connection.cancelled == 1)
    }
}
