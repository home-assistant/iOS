import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// One intent now switches both ways, so each direction is checked for the service it sends.
@Suite(.sharedState)
struct TurnOnOffEntityAppIntentTests {
    /// Toggling is the only direction that is right whatever state the entity is already in, so it is
    /// what an action dropped into a shortcut without the direction set does. The App Shortcuts still
    /// pass a direction of their own, since "turn off" has to mean off.
    @Test func theActionDefaultsToToggle() {
        #expect(TurnOnOffEntityAppIntent().action == .toggle)
    }

    /// What can't be switched is refused before anything is sent: an entity whose server is gone, a
    /// domain with no on and off services, and a scene asked for anything but turning it on.
    @Test func whatCannotBeSwitchedIsRefusedBeforeSending() async throws {
        try await withMockedServer { server, connection in
            await #expect(throws: ShortcutAppIntentError.self) {
                try await ControlEntityIntentRunner.callService(.turnOn, on: Self.entity(serverId: "gone"))
            }
            await #expect(throws: ShortcutAppIntentError.self) {
                try await ControlEntityIntentRunner.callService(
                    .turnOn,
                    on: Self.entity(serverId: server.identifier.rawValue, entityId: "sensor.temperature")
                )
            }
            await #expect(throws: ShortcutAppIntentError.self) {
                try await ControlEntityIntentRunner.callService(
                    .turnOff,
                    on: Self.entity(serverId: server.identifier.rawValue, entityId: "scene.movie")
                )
            }
            #expect(connection.pendingRequests.isEmpty)
        }
    }

    /// A toggle reads the state first, and turns an entity that is on off.
    @Test func aToggleReadsTheStateToPickTheDirection() async throws {
        try await withMockedServer { server, connection in
            let entity = Self.entity(serverId: server.identifier.rawValue)
            let task = Task { try await ControlEntityIntentRunner.callService(.toggle, on: entity) }
            var answered = 0
            var waited = 0
            var requests: [HARequest] = []
            while answered < 2, waited < 6000 {
                if connection.pendingRequests.count > answered {
                    let pending = connection.pendingRequests[answered]
                    requests.append(pending.request)
                    pending.completion(.success(Self.stateResponse(entityId: entity.entityId)))
                    answered += 1
                    continue
                }
                try await Task.sleep(nanoseconds: 5_000_000)
                waited += 1
            }
            let service = try await task.value
            #expect(service == .turnOff)
            #expect(requests.first?.type.command == "states/light.kitchen")
            #expect(requests.last?.data["service"] as? String == "turn_off")
        }
    }

    private static func entity(serverId: String, entityId: String = "light.kitchen") -> ControllableEntityAppEntity {
        .init(
            id: "\(serverId)-\(entityId)",
            entityId: entityId,
            serverId: serverId,
            serverName: "Home",
            areaName: "Kitchen",
            displayString: "Ceiling",
            iconName: "mdi:ceiling-light"
        )
    }

    private func withMockedServer(_ body: (Server, HAMockConnection) async throws -> Void) async throws {
        let previousServers = Current.servers
        let previousApis = Current.cachedApis
        defer {
            Current.servers = previousServers
            Current.cachedApis = previousApis
        }
        let manager = FakeServerManager(initial: 0)
        let server = manager.addFake()
        Current.servers = manager
        let connection = HAMockConnection()
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.cachedApis = [server.identifier: api]
        try await body(server, connection)
    }

    /// A state the read back can decode, so the command builds its card rather than dropping it.
    private static func stateResponse(entityId: String) -> HAData {
        .dictionary([
            "entity_id": entityId,
            "state": "on",
            "last_changed": "2026-09-06T10:00:00.000000+00:00",
            "last_updated": "2026-09-06T10:00:00.000000+00:00",
            "attributes": ["friendly_name": "Ceiling"],
            "context": ["id": "test", "parent_id": NSNull(), "user_id": NSNull()],
        ])
    }

    /// The command sends two requests: the service, then the state it reads back to describe. Both
    /// are answered, or the card is never built and half the command goes unexercised.
    private func serviceCalled(
        _ intent: TurnOnOffEntityAppIntent,
        connection: HAMockConnection,
        entityId: String
    ) async throws -> String? {
        let task = Task { try await intent.perform() }
        var answered = 0
        var waited = 0
        var first: HARequest?
        while answered < 2, waited < 6000 {
            if connection.pendingRequests.count > answered {
                let pending = connection.pendingRequests[answered]
                if answered == 0 { first = pending.request }
                pending.completion(.success(Self.stateResponse(entityId: entityId)))
                answered += 1
                continue
            }
            try await Task.sleep(nanoseconds: 5_000_000)
            waited += 1
        }
        _ = try? await task.value
        return first?.data["service"] as? String
    }

    /// The watch takes the spoken sentence alone, with no card to build, so the runner's own entry
    /// point is exercised rather than only the one the app's card goes through.
    @Test func performSpeaksWhatItDid() async throws {
        try await withMockedServer { server, connection in
            let entity = Self.entity(serverId: server.identifier.rawValue)
            let task = Task { try await ControlEntityIntentRunner.perform(.turnOn, on: entity) }
            // The request only lands once the network information has been refreshed, which takes a while on
            // a loaded machine; giving up keeps a slow refresh from hanging the run on an unanswered perform.
            var waited = 0
            while connection.pendingRequests.isEmpty, waited < 6000 {
                try await Task.sleep(nanoseconds: 5_000_000)
                waited += 1
            }
            guard !connection.pendingRequests.isEmpty else {
                task.cancel()
                Issue.record("the intent sent no request within 10 seconds")
                return
            }
            for pending in connection.pendingRequests {
                pending.completion(.success(Self.stateResponse(entityId: entity.entityId)))
            }

            let dialog = try await task.value

            #expect(dialog.contains(entity.displayString))
        }
    }

    @Test func onSendsTurnOn() async throws {
        try await withMockedServer { server, connection in
            var intent = TurnOnOffEntityAppIntent(action: .on)
            intent.entity = Self.entity(serverId: server.identifier.rawValue)
            let service = try await serviceCalled(intent, connection: connection, entityId: intent.entity.entityId)
            #expect(service == "turn_on")
        }
    }

    @Test func offSendsTurnOff() async throws {
        try await withMockedServer { server, connection in
            var intent = TurnOnOffEntityAppIntent(action: .off)
            intent.entity = Self.entity(serverId: server.identifier.rawValue)
            let service = try await serviceCalled(intent, connection: connection, entityId: intent.entity.entityId)
            #expect(service == "turn_off")
        }
    }

    /// The service still comes from the domain, so the same intent opens a cover.
    @Test func onOpensACover() async throws {
        try await withMockedServer { server, connection in
            var intent = TurnOnOffEntityAppIntent(action: .on)
            intent.entity = Self.entity(serverId: server.identifier.rawValue, entityId: "cover.curtain")
            let service = try await serviceCalled(intent, connection: connection, entityId: intent.entity.entityId)
            #expect(service == "open_cover")
        }
    }

    @Test func eachDirectionMapsToTheRunner() {
        #expect(TurnOnOffActionAppEnum.on.runnerAction == .turnOn)
        #expect(TurnOnOffActionAppEnum.off.runnerAction == .turnOff)
        #expect(TurnOnOffActionAppEnum.toggle.runnerAction == .toggle)
        #expect(TurnOnOffActionAppEnum.caseDisplayRepresentations.count == 3)
    }

    @Test func theSummaryBuilds() {
        #expect(!String(describing: TurnOnOffEntityAppIntent.parameterSummary).isEmpty)
    }
}
