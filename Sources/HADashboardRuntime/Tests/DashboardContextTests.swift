import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What the cards draw from and act through: the requests their controls make, what visibility
/// conditions are checked against, and what the context reads out of the home.
@MainActor
struct DashboardContextTests {
    private func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) throws -> HAEntity {
        try #require(Fixtures.entity(entityId, state, attributes))
    }

    private func context(
        hass: HomeAssistantSnapshot = HomeAssistantSnapshot(),
        entities: [HAEntity] = []
    ) -> (DashboardContext, () -> [DashboardActionRequest]) {
        let context = DashboardContext(hass: hass, states: DashboardStateStore(entities: entities))
        var requests: [DashboardActionRequest] = []
        context.perform = { requests.append($0) }
        return (context, { requests })
    }

    // MARK: - Actions

    @Test func aConfiguredActionBecomesWhatIsAskedOfTheHost() {
        let (context, requests) = context()
        let call = HADashboardServiceCall(domain: "scene", service: "turn_on", target: ["entity_id": "scene.movie"])

        context.run(nil)
        context.run(HADashboardAction.none)
        context.run(nil, entityId: "light.a", fallback: .moreInfo(entityId: nil))
        context.run(.moreInfo(entityId: "light.b"), entityId: "light.a")
        // About "this entity" on a card with none: nothing to open or toggle.
        context.run(.moreInfo(entityId: nil))
        context.run(.toggle)
        context.run(.toggle, entityId: "light.a")
        context.run(.url(path: "https://example.com"))
        context.run(.performAction(call))
        context.run(.assist(pipelineId: nil, startListening: false))
        context.run(.fireDomEvent(["browser_mod": ["service": "popup"]]))
        context.run(.unknown("teleport"))

        #expect(requests() == [
            .moreInfo(entityId: "light.a"),
            .moreInfo(entityId: "light.b"),
            .toggle(entityId: "light.a"),
            .openURL("https://example.com"),
            .performAction(call),
            .assist,
            .homePanel(["browser_mod": ["service": "popup"]]),
            .unsupported(action: "teleport"),
        ])
    }

    @Test func whereADoubleTapDoesSomethingATapWaitsForASecond() async throws {
        let (context, requests) = context()
        let wait = DashboardContext.doubleTapInterval * 3

        // One tap: the tap's action, once the wait is over.
        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        #expect(requests().isEmpty)
        try await Task.sleep(for: wait)
        #expect(requests() == [.toggle(entityId: "light.a")])

        // Two: the double tap's action instead.
        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        try await Task.sleep(for: wait)
        #expect(requests() == [.toggle(entityId: "light.a"), .moreInfo(entityId: "light.a")])

        // A double tap that does nothing does not hold the tap back.
        context.run(.toggle, entityId: "light.b", doubleTap: HADashboardAction.none)
        #expect(requests().last == .toggle(entityId: "light.b"))
    }

    @Test func anActionThatActsIsFeltAndOneThatOnlyGoesSomewhereIsNot() {
        let (context, _) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }
        let call = HADashboardServiceCall(domain: "scene", service: "turn_on")

        context.run(.navigate(path: "/home", replace: false))
        context.run(.moreInfo(entityId: "light.a"))
        #expect(felt.isEmpty)

        context.run(.toggle, entityId: "light.a")
        context.run(.performAction(call))
        context.run(.confirmed(.performAction(call), HADashboardActionConfirmation(text: "Sure?")))
        #expect(felt == [.tap, .tap, .warning])
        #expect(DashboardFeedback.allCases.map(\.rawValue) == ["tap", "warning"])
    }

    @Test func aCardsOwnControlsCallAnActionOnTheirEntity() {
        let (context, requests) = context()

        context.callService(domain: .light, service: .turnOn, entityId: "light.a")
        context.callService(domain: .light, service: .turnOn, entityId: "light.a", data: ["brightness_pct": 40])
        context.setPower(false, entityId: "switch.plug")
        context.setPower(true, entityIds: ["light.a", "light.b"])

        #expect(requests() == [
            .performAction(HADashboardServiceCall(
                domain: "light",
                service: "turn_on",
                target: ["entity_id": "light.a"]
            )),
            .performAction(HADashboardServiceCall(
                domain: "light",
                service: "turn_on",
                target: ["entity_id": "light.a"],
                data: ["brightness_pct": 40]
            )),
            .performAction(HADashboardServiceCall(
                domain: "homeassistant",
                service: "turn_off",
                target: ["entity_id": ["switch.plug"]]
            )),
            .performAction(HADashboardServiceCall(
                domain: "homeassistant",
                service: "turn_on",
                target: ["entity_id": ["light.a", "light.b"]]
            )),
        ])
    }

    // MARK: - Conditions

    @Test func conditionsAreCheckedAgainstTheStatesAndWhoIsLooking() throws {
        let (context, _) = context(
            hass: HomeAssistantSnapshot(user: DashboardUser(id: "user-1")),
            entities: [
                try entity("light.a", "on", ["brightness": 128, "effect": "rainbow", "nothing": NSNull()]),
            ]
        )
        let now = Date(timeIntervalSince1970: 1000)

        let conditions = context.conditionContext(viewColumns: 3, entityId: "light.a", now: now)

        #expect(conditions.state("light.a") == "on")
        #expect(conditions.state("light.gone") == nil)
        #expect(conditions.attribute("light.a", "effect") == "rainbow")
        #expect(conditions.attribute("light.a", "brightness") == "128")
        #expect(conditions.attribute("light.a", "nothing") == nil)
        #expect(conditions.attribute("light.a", "missing") == nil)
        #expect(conditions.viewColumns == 3)
        #expect(conditions.userId == "user-1")
        #expect(conditions.entityId == "light.a")
        #expect(conditions.now == now)
    }

    @Test func aConditionSeesTheStatesAsTheyWereWhenItWasAsked() throws {
        let (context, _) = context(entities: [try entity("light.a", "on")])
        let conditions = context.conditionContext(viewColumns: nil)

        context.states.update(HACachedStates(entitiesDictionary: ["light.a": try entity("light.a", "off")]))

        #expect(conditions.state("light.a") == "on")
        #expect(context.conditionContext(viewColumns: nil).state("light.a") == "off")
    }

    // MARK: - Reading the home

    @Test func updatesThatCanBeInstalledAreCounted() throws {
        let hass = HomeAssistantSnapshot(
            states: [
                DashboardEntityState(entityId: "update.core", state: "on"),
                DashboardEntityState(entityId: "update.addon", state: "on"),
                DashboardEntityState(entityId: "update.hidden", state: "on"),
                DashboardEntityState(entityId: "update.done", state: "off"),
                DashboardEntityState(entityId: "light.a", state: "on"),
            ],
            entities: [DashboardEntityRegistryEntry(entityId: "update.hidden", isHidden: true)]
        )
        let (context, _) = context(hass: hass, entities: [
            try entity("update.core", "on", ["supported_features": 1]),
            // An update that cannot be installed from here is not one to count.
            try entity("update.addon", "on", ["supported_features": 4]),
            try entity("update.hidden", "on", ["supported_features": 1]),
            try entity("update.done", "off", ["supported_features": 1]),
            try entity("light.a", "on", ["supported_features": 1]),
        ])

        #expect(context.installableUpdateCount == 1)
    }

    @Test func theRegistriesItIsGivenAreTheOnesNamesAreReadFrom() throws {
        let (context, _) = context(entities: [try entity("light.a", "on", ["friendly_name": "Lamp"])])
        #expect(context.entityName("light.a") == "Lamp")
        #expect(context.entityName("light.gone") == "light.gone")

        context.update(
            hass: HomeAssistantSnapshot(entities: [DashboardEntityRegistryEntry(entityId: "light.a", name: "Ceiling")]),
            wording: DashboardWording()
        )

        #expect(context.entityName("light.a") == "Ceiling")
        #expect(context.hass.entities["light.a"]?.name == "Ceiling")
    }
}
