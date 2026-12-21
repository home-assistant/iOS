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
        #expect(connection.sentCommands == ["call_service"])
        #expect(connection.sentData.first?["service"] as? String == "turn_on")
    }

    /// The state decides the service, and is handed back so the caller can tell when it has moved.
    @Test(arguments: [("on", "turn_off"), ("off", "turn_on")])
    func aStateAwareToggleHandsBackTheStateItDecidedOn(state: String, service: String) async throws {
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
        #expect(connection.sentCommands == ["states/light.kitchen", "call_service"])
        #expect(connection.sentData.last?["service"] as? String == service)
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
