import Foundation
import HAKit
@testable import Shared
import Testing

struct EntityTogglerTests {
    @Test func errorsDescribeWhatCannotBeToggled() {
        #expect(EntityToggler.ToggleError.domainNotToggleable(.sensor).errorDescription == "sensor cannot be toggled")
        #expect(
            EntityToggler.ToggleError.stateUnavailable("light.kitchen").errorDescription
                == "No state available for light.kitchen"
        )
    }

    @Test func aDomainWithoutOnAndOffIsRefused() async {
        let connection = RespondingHAConnection { _ in .success(.empty) }
        await #expect(throws: EntityToggler.ToggleError.self) {
            try await EntityToggler.toggle(domain: .sensor, entityId: "sensor.temperature", connection: connection)
        }
        #expect(connection.sentCommands.isEmpty)
    }

    /// A scene has the same service either way, so it is turned on without reading its state.
    @Test func aSingleServiceDomainSkipsTheStateLookup() async throws {
        let connection = RespondingHAConnection { _ in .success(.empty) }
        let previousState = try await EntityToggler.toggle(
            domain: .scene,
            entityId: "scene.movie",
            connection: connection
        )
        #expect(previousState == nil)
        #expect(connection.sentCommands == ["services/scene/turn_on"])
        #expect(connection.sentData.first?["entity_id"] as? String == "scene.movie")
    }

    /// The state decides the service, and is handed back so the caller can tell when it has moved.
    @Test(arguments: [("on", "services/light/turn_off"), ("off", "services/light/turn_on")])
    func aStateAwareToggleCallsTheOppositeServiceOverREST(state: String, command: String) async throws {
        let connection = RespondingHAConnection { request in
            request.type.command == "states/light.kitchen"
                ? .success(.dictionary(["entity_id": "light.kitchen", "state": state]))
                : .success(.empty)
        }
        let previousState = try await EntityToggler.toggle(
            domain: .light,
            entityId: "light.kitchen",
            connection: connection
        )
        #expect(previousState == state)
        #expect(connection.sentCommands == ["states/light.kitchen", command])
        #expect(connection.sentData.last?["entity_id"] as? String == "light.kitchen")
    }

    @Test func aStateWithoutValueCannotBeToggled() async {
        let connection = RespondingHAConnection { _ in .success(.dictionary(["entity_id": "light.kitchen"])) }
        await #expect(throws: EntityToggler.ToggleError.self) {
            try await EntityToggler.toggle(domain: .light, entityId: "light.kitchen", connection: connection)
        }
        #expect(connection.sentCommands == ["states/light.kitchen"])
    }

    @Test func aFailedStateLookupIsThrown() async {
        let connection = RespondingHAConnection { _ in .failure(.internal(debugDescription: "offline")) }
        await #expect(throws: HAError.self) {
            try await EntityToggler.toggle(domain: .light, entityId: "light.kitchen", connection: connection)
        }
    }
}
