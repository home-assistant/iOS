import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the automation, script and scene editors, the traces and the blueprints ask of the server
/// over the WebSocket: each request goes out as its own command with its own fields, once when it
/// changes something, and comes back as the server's reply or what it said went wrong. What they
/// follow is a subscription for as long as it is read.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientAutomationsTests {
    @Test func everyRequestIsSentAsItsCommandWithItsFields() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["command": request.type.command]))
        })
        for request in AutomationsServerRequest.webSocketSamples {
            let name = try #require(request.command)
            let reply = try await stub.client.automations(request).get()
            #expect(reply["command"] == .string(name))
            let sent = try #require(stub.connection.sent.last)
            #expect(sent.type.command == name)
            // Field for field, as the pages give them.
            let fields = try #require(
                (request.body?.jsonText ?? "{}").data(using: .utf8)
                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? NSDictionary }
            )
            #expect(NSDictionary(dictionary: sent.data) == fields, "\(name)")
            // A change is sent once: it is not sent again when the connection comes back.
            #expect(sent.shouldRetry == !request.changesServer, "\(name)")
        }
        #expect(stub.sentCommands.count == AutomationsServerRequest.webSocketSamples.count)
    }

    /// An explicit `null` among a request's fields is sent, not dropped.
    @Test func aNullAmongTheFieldsIsSent() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        // Spelled out: a dictionary literal of the kit's values leaves a `null` out.
        let variables = HADashboardValue.object(["until": .null, "minutes": 5])
        _ = await stub.client.automations(.runScript(entityId: "script.good_night", variables: variables))
        let sent = try #require(stub.sentData(.callService))
        #expect(sent["domain"] as? String == "script")
        #expect(sent["service"] as? String == "good_night")
        let data = try #require(sent["service_data"] as? [String: Any])
        #expect(data["until"] is NSNull)
        #expect(data["minutes"] as? Int == 5)
    }

    @Test func aRequestTheServerAnswersNothingToIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let reply = try await stub.client.automations(.deleteBlueprint(domain: .script, path: "a.yaml")).get()
        #expect(reply == .null)
    }

    @Test func aRefusedRequestSaysWhatTheServerSaid() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "home_assistant_error", message: "Blueprint in use")))
        })
        let result = await stub.client.automations(.deleteBlueprint(domain: .automation, path: "a.yaml"))
        guard case let .failure(error) = result else {
            Issue.record("Expected a failure, got \(result)")
            return
        }
        #expect(error.message?.contains("Blueprint in use") == true)
    }

    /// A domain or a kind the app does not know makes no command of the vocabulary: nothing is sent.
    @Test func whatIsNoCommandOfTheVocabularyIsNotSent() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let unknownDomain = await stub.client.automations(.stateConfig(domain: .unknown, entityId: "x.y"))
        let unknownKind = await stub.client.automations(.deviceAutomations(kind: .unknown, deviceId: "d"))
        #expect(unknownDomain == .failure(DashboardPanelError(message: nil)))
        #expect(unknownKind == .failure(DashboardPanelError(message: nil)))
        #expect(stub.sentCommands.isEmpty)
    }

    /// Fields that cannot be written as JSON are not replaced by none: the command is not sent.
    @Test func fieldsThatAreNotJSONAreNotSent() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let variables = HADashboardValue.object(["minutes": .number(.infinity)])
        let result = await stub.client.automations(.runScript(entityId: "script.good_night", variables: variables))
        #expect(result == .failure(DashboardPanelError(message: nil)))
        #expect(stub.sentCommands.isEmpty)
    }

    /// The server quotes what it refuses, and a trigger can hold a webhook's id: of a failure only
    /// its kind is logged.
    @Test func ofAFailureOnlyItsKindIsLogged() {
        let refusal = HAError.external(.init(
            code: "invalid_format",
            message: "extra keys not allowed @ data['webhook_idd']. Got 's3cret-hook'"
        ))
        let line = DashboardServerClient.automationsFailureLog("validate_config", error: refusal)
        #expect(line == "Dashboard: validate_config failed: invalid_format")

        let status = HomeAssistantRESTError.unacceptableStatus(code: 400, body: #"{"message":"Got 's3cret-hook'"}"#)
        let rest = DashboardServerClient.automationsFailureLog("POST config/automation/config/1", error: status)
        #expect(rest == "Dashboard: POST config/automation/config/1 failed with status 400")

        let other = DashboardServerClient.automationsFailureLog("trace/list", error: URLError(.timedOut))
        #expect(other == "Dashboard: trace/list failed")
    }

    // MARK: - What the editors follow

    @Test(arguments: [
        (AutomationsServerSubscription.triggerPlatforms, DashboardServerSubscription.triggerPlatforms),
        (.conditionPlatforms, .conditionPlatforms),
    ])
    func whatTheIntegrationsOfferIsFollowed(
        subscription: AutomationsServerSubscription,
        name: DashboardServerSubscription
    ) async {
        let message: [String: Any] = ["light.turned_on": ["fields": [String: Any]()]]
        let stub = DashboardTestServer.install(events: [name.rawValue: [message]])
        let messages = await first(1, of: stub.client.automationsUpdates(subscription))
        #expect(messages == [["light.turned_on": ["fields": [:]]]])
        #expect(stub.connection.subscriptions.first?.type.command == name.rawValue)
        #expect(stub.connection.subscriptions.first?.data.isEmpty == true)
    }

    @Test func aTriggerIsFollowedWithItsFields() async throws {
        let stub = DashboardTestServer.install(events: ["subscribe_trigger": [["variables": ["trigger": [:]]]]])
        let trigger: HADashboardValue = ["trigger": "state", "entity_id": "light.a"]
        let messages = await first(1, of: stub.client.automationsUpdates(.trigger(trigger, variables: ["x": 1])))
        #expect(messages.count == 1)
        let sent = try #require(stub.connection.subscriptions.first)
        #expect(sent.type.command == "subscribe_trigger")
        #expect((sent.data["trigger"] as? [String: Any])?["entity_id"] as? String == "light.a")
        #expect((sent.data["variables"] as? [String: Any])?["x"] as? Int == 1)
    }

    @Test func aConditionIsFollowedWithItsFields() async throws {
        let stub = DashboardTestServer.install(events: ["subscribe_condition": [["result": true]]])
        let condition: HADashboardValue = ["condition": "state", "entity_id": "light.a", "state": "on"]
        let messages = await first(1, of: stub.client.automationsUpdates(.condition(condition)))
        #expect(messages == [["result": true]])
        let sent = try #require(stub.connection.subscriptions.first)
        #expect(sent.type.command == "subscribe_condition")
        #expect((sent.data["condition"] as? [String: Any])?["state"] as? String == "on")
    }

    @Test func aRefusedSubscriptionFinishes() async {
        let stub = DashboardTestServer.install()
        await #expect(first(1, of: stub.client.automationsUpdates(.triggerPlatforms)).isEmpty)
    }

    @Test func nothingIsFollowedOnAServerThatCannotBeReached() async {
        let client = DashboardServerClient(server: DashboardTestServer.installUnreachable())
        await #expect(first(1, of: client.automationsUpdates(.conditionPlatforms)).isEmpty)
    }

    @Test func everySubscriptionOfThePagesIsOneOfTheVocabulary() {
        let subscriptions: [AutomationsServerSubscription] = [
            .triggerPlatforms, .conditionPlatforms, .trigger([:], variables: nil), .condition([:]),
        ]
        #expect(subscriptions.map { DashboardServerSubscription(rawValue: $0.command) } == [
            .triggerPlatforms, .conditionPlatforms, .trigger, .condition,
        ])
    }

    /// Up to the first `count` elements of a stream, fewer when it finishes before; the stream is
    /// then dropped, which ends its subscription.
    private func first<Element>(_ count: Int, of stream: AsyncStream<Element>) async -> [Element] {
        var elements: [Element] = []
        for await element in stream {
            elements.append(element)
            if elements.count == count {
                break
            }
        }
        return elements
    }
}
