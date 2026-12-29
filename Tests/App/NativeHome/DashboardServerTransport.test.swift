import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the dashboards send a server and how its replies come back: the commands' payloads and
/// retries, the replies as JSON, failures, actions, pictures' origin and the subscriptions.
///
/// `.isolatedEnvironment`: the server and API cache are installed per test; the stub connection
/// answers everything synchronously.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerTransportTests {
    // MARK: - Commands

    @Test func aCommandIsSentByItsNameWithItsData() async throws {
        let (server, connection) = install { _ in .success(HAData(value: ["ok": true])) }
        _ = try await AppIntentServerAPI.reply(to: .history, on: server, data: ["entity_ids": ["light.a"]])
        let sent = try #require(connection.sent.first)
        #expect(sent.type.command == "history/history_during_period")
        #expect(sent.data["entity_ids"] as? [String] == ["light.a"])
        #expect(sent.shouldRetry)
    }

    @Test func aChangeIsNotSentAgainAfterReconnecting() async throws {
        let (server, connection) = install { _ in .success(.empty) }
        _ = try await AppIntentServerAPI.reply(to: .fireEvent, on: server, data: ["event_type": "test"])
        #expect(connection.sent.first?.shouldRetry == false)
    }

    @Test(arguments: DashboardServerCommand.allCases)
    func onlyReadsAreRetried(command: DashboardServerCommand) {
        #expect(AppIntentServerAPI.request(for: command, data: [:]).shouldRetry == !command.changesServer)
    }

    @Test func everyReplyShapeComesBackAsJSON() async throws {
        let replies: [String: HAData] = [
            "get_config": HAData(value: ["location_name": "Home"]),
            "get_panels": HAData(value: [["url_path": "energy"]]),
            "auth/current_user": .primitive("text"),
            "repairs/list_issues": .empty,
        ]
        let (server, _) = install { request in
            replies[request.type.command].map { .success($0) } ?? .failure(widgetStubUnexpected)
        }
        let configuration = try await AppIntentServerAPI.reply(to: .serverConfiguration, on: server)
        let panels = try await AppIntentServerAPI.reply(to: .panels, on: server)
        let user = try await AppIntentServerAPI.reply(to: .currentUser, on: server)
        let repairs = try await AppIntentServerAPI.reply(to: .repairs, on: server)
        #expect(configuration == #"{"location_name":"Home"}"#)
        #expect(panels == #"[{"url_path":"energy"}]"#)
        #expect(user == #""text""#)
        #expect(repairs == "null")
    }

    @Test func aRefusedCommandThrows() async throws {
        let (server, _) = install { _ in .failure(widgetStubUnexpected) }
        await #expect(throws: HAError.self) {
            try await AppIntentServerAPI.reply(to: .states, on: server)
        }
    }

    @Test func theEntityOrderIsTheStatesIds() async throws {
        let (server, _) = install { _ in
            .success(HAData(value: [["entity_id": "light.b"], ["entity_id": "light.a"], ["state": "on"]]))
        }
        let order = try await AppIntentServerAPI.entityOrder(on: server)
        #expect(order == #"["light.b","light.a"]"#)
    }

    // MARK: - Actions

    @Test func anActionsTargetGoesBesideItsData() async throws {
        let (server, connection) = install { _ in .success(.empty) }
        try await AppIntentServerAPI.performAction(
            on: server,
            domain: "light",
            service: "turn_on",
            target: ["entity_id": "light.a"],
            data: ["brightness": 10, "entity_id": "light.b"]
        )
        let sent = try #require(connection.sent.first)
        #expect(sent.type.command == "call_service")
        let serviceData = try #require(sent.data["service_data"] as? [String: Any])
        #expect(serviceData["brightness"] as? Int == 10)
        #expect(serviceData["entity_id"] as? String == "light.a")
    }

    @Test(arguments: [
        ("lock.door", "locked", "lock", "unlock"),
        ("lock.door", "unlocked", "lock", "lock"),
        ("light.desk", "on", "light", "turn_off"),
        ("light.desk", "off", "light", "turn_on"),
        ("cover.blind", "closed", "cover", "open_cover"),
        ("automation.arrival", "off", "automation", "turn_on"),
        ("automation.arrival", "on", "automation", "turn_off"),
        ("automation.arrival", "", "homeassistant", "toggle"),
        ("script.leave", "off", "script", "turn_on"),
        ("script.leave", "on", "script", "turn_off"),
        ("group.lights", "on", "homeassistant", "turn_off"),
        ("button.restart", "2026-12-01T10:00:00+00:00", "button", "press"),
        ("scene.movie", "", "scene", "turn_on"),
        ("lock.door", "", "homeassistant", "toggle"),
        ("unknown_domain.thing", "on", "homeassistant", "toggle"),
    ])
    func aToggleDoesWhatTheStateCallsFor(
        entityId: String,
        state: String,
        domain: String,
        service: String
    ) async throws {
        let (server, connection) = install { _ in .success(.empty) }
        let intent = ToggleDashboardEntityAppIntent(
            serverId: server.identifier.rawValue,
            entityId: entityId,
            state: state
        )
        _ = try await intent.perform()
        let sent = try #require(connection.sent.first)
        #expect(sent.data["domain"] as? String == domain)
        #expect(sent.data["service"] as? String == service)
        #expect((sent.data["service_data"] as? [String: Any])?["entity_id"] as? String == entityId)
    }

    // MARK: - Pictures

    @Test(arguments: [
        ("https://ha.example.com:8123/api/image/a", true),
        ("https://HA.example.com:8123/local/b.png", true),
        ("https://ha.example.com:8080/b.png", false),
        ("http://ha.example.com:8123/b.png", false),
        ("https://images.example.com/b.png", false),
    ])
    func onlyTheServersOwnPicturesAreFetchedSignedIn(address: String, isServer: Bool) throws {
        let serverURL = try #require(URL(string: "https://ha.example.com:8123"))
        let url = try #require(URL(string: address))
        #expect(AppIntentServerAPI.isServerOrigin(url, serverURL: serverURL) == isServer)
    }

    @Test func aRelativePictureIsTheServers() throws {
        let serverURL = try #require(URL(string: "https://ha.example.com:8123"))
        let url = try #require(URL(string: "/api/image/serve/abc/512x512", relativeTo: serverURL))
        #expect(AppIntentServerAPI.isServerOrigin(url, serverURL: serverURL))
        #expect(!AppIntentServerAPI.isServerOrigin(url, serverURL: nil))
    }

    // MARK: - Statistics

    @Test func aStatisticShownInAUnitItIsNotKeptInHasThatUnit() {
        let metadata = DashboardServerClient.statisticsMetadata(fromReply: """
        [
          {"statistic_id": "sensor.kept", "name": "Kept", "statistics_unit_of_measurement": "kWh",
           "display_unit_of_measurement": "Wh"},
          {"statistic_id": "sensor.shown", "display_unit_of_measurement": "W"},
          {"statistic_id": "sensor.none"},
          {"name": "No id"}
        ]
        """)
        #expect(metadata.count == 3)
        #expect(metadata["sensor.kept"]?.name == "Kept")
        #expect(metadata["sensor.kept"]?.unit == "kWh")
        #expect(metadata["sensor.shown"]?.unit == "W")
        #expect(metadata["sensor.none"]?.unit == nil)
    }

    // MARK: - Subscriptions

    @Test func aSubscriptionFollowsAfterEveryReconnection() {
        let connection = WidgetStubConnection(respond: { _ in .failure(widgetStubUnexpected) })
        _ = DashboardServerConnection(connection: connection).subscribe(to: .todoItems) { _ in }
        let request = connection.subscriptions.first
        #expect(request?.type.command == "todo/item/subscribe")
        #expect(request?.shouldRetry == true)
        #expect(request?.retryDuration == nil)
    }

    @Test func aRefusedForecastFinishes() async {
        let (server, _) = install(subscriptions: { _ in (.failure(widgetStubUnexpected), []) })
        var forecasts = 0
        for await _ in DashboardServerClient(server: server).forecasts(of: "weather.home", type: "daily") {
            forecasts += 1
        }
        #expect(forecasts == 0)
    }

    @Test func refusedListsAndCalendarsFinish() async {
        let (server, _) = install(subscriptions: { _ in (.failure(widgetStubUnexpected), []) })
        let client = DashboardServerClient(server: server)
        for await _ in client.todoItems(of: "todo.shopping") {}
        for await _ in client.timerListTimers(of: "timer_list.kitchen") {}
        for await _ in client.calendarEvents(of: "calendar.home", from: Date(), to: Date()) {}
    }

    @Test func aSubscriptionIsCancelledOnTheMainActor() async {
        let cancelled = CancelledOn()
        let token = MainActorCancellable(token: cancelled)
        await Task.detached {
            token.cancel()
        }.value
        await cancelled.waitUntilCancelled()
        #expect(cancelled.wasOnMainThread == true)
    }

    // MARK: - Helpers

    private func install(
        _ respond: @escaping WidgetStubConnection.Responder = { _ in .failure(widgetStubUnexpected) },
        subscriptions: @escaping WidgetStubConnection.SubscriptionResponder = { _ in (nil, []) }
    ) -> (Server, WidgetStubConnection) {
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: .fake())
        Current.servers = servers
        let connection = WidgetStubConnection(respond: respond, subscriptions: subscriptions)
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return (server, connection)
    }
}

/// A subscription's token that remembers which thread cancelled it.
private final class CancelledOn: HACancellable, @unchecked Sendable {
    private(set) var wasOnMainThread: Bool?
    private var waiting: CheckedContinuation<Void, Never>?

    func cancel() {
        wasOnMainThread = Thread.isMainThread
        DispatchQueue.main.async { [self] in
            waiting?.resume()
            waiting = nil
        }
    }

    @MainActor
    func waitUntilCancelled() async {
        guard wasOnMainThread == nil else {
            return
        }
        await withCheckedContinuation { waiting = $0 }
    }
}
