import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// A row of the activity page says what the frontend's says of the same entry.
@MainActor
struct LogbookRowTests {
    private func context() throws -> DashboardContext {
        var hass = HomeAssistantSnapshot()
        hass.areas = [DashboardArea(areaId: "kitchen", name: "Kitchen")]
        hass.devices = ["hue": DashboardDevice(id: "hue", name: "Hue bulb", areaId: "kitchen")]
        hass.entities = [
            "light.ceiling": DashboardEntityRegistryEntry(
                entityId: "light.ceiling", deviceId: "hue", name: "Ceiling", hasEntityName: true
            ),
        ]
        let entities = try [
            #require(Fixtures.entity("light.ceiling", "on", ["friendly_name": "Ceiling"])),
            #require(Fixtures.entity("automation.evening", "on", ["friendly_name": "Evening lights"])),
            #require(Fixtures.entity("script.wake", "off", ["friendly_name": "Wake up"])),
        ]
        return DashboardContext(hass: hass, states: DashboardStateStore(entities: entities))
    }

    @Test func anEntityChangingStateIsItsNameItsStateAndWhereItIs() throws {
        let context = try context()
        let row = try #require(LogbookRow(
            entry: [
                "when": 1_797_585_900, "entity_id": "light.ceiling", "state": "on",
                "context_event_type": "automation_triggered", "context_entity_id": "automation.evening",
            ],
            context: context,
            userNames: [:]
        ))
        let light = try #require(context.states.entity("light.ceiling"))
        #expect(row.category == .entity)
        #expect(row.subject == "Ceiling")
        #expect(row.value == context.presenter.stateName("on", of: light))
        #expect(row.valueIsState)
        #expect(row.context == "Kitchen ▸ Hue bulb")
        #expect(row.cause == LogbookCause(kind: .automation, name: "Evening lights"))
        #expect(row.causePhrase(strings: DashboardStrings())! == ("By automation: ", "Evening lights"))
        #expect(row.when == Date(timeIntervalSince1970: 1_797_585_900))
    }

    @Test func aRunSaysItRanAndWhatStartedIt() throws {
        let context = try context()
        let automation = try #require(LogbookRow(
            entry: [
                "when": 1, "entity_id": "automation.evening", "domain": "automation",
                "message": "triggered by Home Assistant starting", "source": "Home Assistant starting",
            ],
            context: context,
            userNames: [:]
        ))
        #expect(automation.category == .automation)
        #expect(automation.value == "Triggered")
        #expect(automation.cause == LogbookCause(kind: .homeassistant, name: "Home Assistant starting"))

        let script = try #require(LogbookRow(
            entry: ["when": 1, "entity_id": "script.wake", "domain": "script", "message": "started", "source": "time"],
            context: context,
            userNames: [:]
        ))
        #expect(script.value == "Ran")
        #expect(script.causePhrase(strings: DashboardStrings())! == ("Scheduled", nil))
    }

    @Test func aPersonComesBeforeWhatTheContextSaysButAfterARun() throws {
        let context = try context()
        let byPerson = try #require(LogbookRow(
            entry: [
                "when": 1, "entity_id": "light.ceiling", "state": "off", "context_user_id": "u1",
                "context_event_type": "call_service", "context_domain": "light",
            ],
            context: context,
            userNames: ["u1": "Bruno"]
        ))
        #expect(byPerson.causePhrase(strings: DashboardStrings())! == ("By Bruno", nil))
    }

    @Test func momentsSayWhatHappenedAndMessagesNameTheirEntities() throws {
        let context = try context()
        let button = try #require(LogbookRow(
            entry: ["when": 1, "entity_id": "button.doorbell", "state": "2026-12-18T10:00:00+00:00"],
            context: context,
            userNames: [:]
        ))
        #expect(button.value == "Pressed")

        let message = try #require(LogbookRow(
            entry: [
                "when": 1,
                "name": "Home Assistant",
                "message": "turned on light.ceiling",
                "domain": "homeassistant",
            ],
            context: context,
            userNames: [:]
        ))
        #expect(message.category == .integration)
        #expect(!message.valueIsState)
        let light = try #require(context.states.entity("light.ceiling"))
        #expect(message.value == "turned on \(context.presenter.name(entityId: "light.ceiling", entity: light))")
        #expect(message.subject == "Home Assistant")
    }
}
