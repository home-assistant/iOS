@testable import HADashboardRuntime
import Testing

/// What caused an entry of the logbook, read from its context as the frontend reads it.
struct LogbookCauseTests {
    private func cause(_ entry: HADashboardValue) -> LogbookCause? {
        LogbookCause(
            entry: entry,
            userNames: ["user-1": "Bruno Pantaleão"],
            entityName: { ["automation.morning": "Morning lights", "binary_sensor.door": "Front door"][$0] },
            domainName: { $0.capitalized }
        )
    }

    @Test func aPersonWhoDidItComesFirst() {
        #expect(
            cause(["context_user_id": "user-1", "context_event_type": "call_service", "context_domain": "light"])
                == LogbookCause(kind: .user, name: "Bruno Pantaleão")
        )
        // A user the home has no person for is not named.
        #expect(cause(["context_user_id": "user-2"]) == nil)
    }

    @Test func anAutomationOrAScriptThatRanIsNamed() {
        #expect(
            cause(["context_event_type": "automation_triggered", "context_entity_id": "automation.morning"])
                == LogbookCause(kind: .automation, name: "Morning lights")
        )
        // One the home no longer has keeps the name the entry carries.
        #expect(cause([
            "context_event_type": "script_started",
            "context_entity_id": "script.gone",
            "context_name": "Goodnight",
        ]) == LogbookCause(kind: .script, name: "Goodnight"))
    }

    @Test func anActionIsItsIntegrations() {
        #expect(
            cause(["context_event_type": "call_service", "context_domain": "light"])
                == LogbookCause(kind: .integration, name: "Light", domain: "light")
        )
    }

    @Test func anotherEntityChangingIsNamed() {
        #expect(
            cause(["context_state": "on", "context_entity_id": "binary_sensor.door"])
                == LogbookCause(kind: .state, name: "Front door")
        )
        #expect(cause([
            "context_state": "on",
            "context_entity_id": "sensor.gone",
            "context_entity_id_name": "Old sensor",
        ]) == LogbookCause(kind: .state, name: "Old sensor"))
    }

    @Test func aContextThatOnlyHasANameIsAnIntegration() {
        #expect(cause(["context_name": "Sun"]) == LogbookCause(kind: .integration, name: "Sun"))
        #expect(cause(["state": "on"]) == nil)
    }

    @Test func aPersonIsDrawnByTheirInitials() {
        #expect(LogbookCause.initials(of: "CITest") == "C")
        #expect(LogbookCause.initials(of: "Bruno Pantaleão") == "BP")
        #expect(LogbookCause.initials(of: " Ana Maria da Silva ") == "AMd")
        #expect(LogbookCause.initials(of: "") == "?")
    }

    @Test func peopleAreNamedFromThePersonEntities() {
        let names = LogbookCause.userNames(in: [
            Fixtures.entity("person.bruno", "home", ["user_id": "user-1", "friendly_name": "Bruno"]),
            Fixtures.entity("person.guest", "home", ["friendly_name": "Guest"]),
            Fixtures.entity("light.user", "on", ["user_id": "user-9", "friendly_name": "Not a person"]),
        ].compactMap { $0 })
        #expect(names == ["user-1": "Bruno"])
    }

    @Test func theKindsAreTheFrontendsAndEachHasItsIcon() {
        #expect(LogbookCauseKind.allCases.map(\.rawValue) == [
            "user", "automation", "script", "state", "integration", "scheduled", "homeassistant",
        ])
        #expect(LogbookCauseKind.automation.icon == .robotIcon)
        #expect(LogbookCauseKind.script.icon == .scriptTextIcon)
        #expect(LogbookCauseKind.state.icon == .stateMachineIcon)
        #expect(LogbookCauseKind.user.icon == nil)
        #expect(LogbookCauseKind.integration.icon == nil)
    }
}
