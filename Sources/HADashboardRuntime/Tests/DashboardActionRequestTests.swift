import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What a tap asks of whoever shows the dashboard: an action that is to be confirmed is asked
/// about, and what has no native version is named.
@MainActor
struct DashboardActionRequestTests {
    private let call = HADashboardServiceCall(domain: "lock", service: "unlock")

    private func context(userId: String? = "user-1") -> (DashboardContext, () -> [DashboardActionRequest]) {
        let context = DashboardContext(
            hass: HomeAssistantSnapshot(user: userId.map { DashboardUser(id: $0) })
        )
        var requests: [DashboardActionRequest] = []
        context.perform = { requests.append($0) }
        return (context, { requests })
    }

    @Test func anActionWithAConfirmationIsAskedAboutBeforeItRuns() {
        let (context, requests) = context()
        let confirmation = HADashboardActionConfirmation(text: "Unlock?")
        context.run(.confirmed(.performAction(call), confirmation), entityId: "lock.door")
        let request = DashboardConfirmationRequest(
            action: .performAction(call),
            entityId: "lock.door",
            confirmation: confirmation
        )
        #expect(requests() == [.confirm(request)])
        #expect(context.confirmationText(for: request) == "Unlock?")

        context.confirm(request)
        #expect(requests().last == .performAction(call))
    }

    @Test func aUserTheConfirmationExemptsIsNotAsked() {
        let (context, requests) = context()
        let confirmation = HADashboardActionConfirmation(exemptedUserIds: ["user-1"])
        context.run(.confirmed(.performAction(call), confirmation))
        #expect(requests() == [.performAction(call)])

        let (other, otherRequests) = self.context(userId: "user-2")
        other.run(.confirmed(.performAction(call), confirmation))
        #expect(otherRequests().first.map { request in
            if case .confirm = request { true } else { false }
        } == true)
    }

    @Test func aConfirmationWithNoQuestionAsksAboutTheAction() {
        let (context, _) = context()
        let asked: (HADashboardAction) -> String = { action in
            context.confirmationText(for: DashboardConfirmationRequest(
                action: action,
                entityId: nil,
                confirmation: HADashboardActionConfirmation()
            ))
        }
        #expect(asked(.performAction(call)) == "Are you sure you want to run action “lock.unlock”?")
        #expect(asked(.toggle) == "Are you sure you want to run action “toggle”?")
        #expect(asked(.navigate(path: "/config", replace: false)).contains("“navigate”"))
        #expect(asked(.unknown("teleport")).contains("“teleport”"))
    }

    @Test func aTapThatGoesSomewhereSaysWhatWasTapped() {
        let (context, requests) = context()
        let action = HADashboardAction.navigate(path: "/home/areas-kitchen", replace: false)

        context.run(action)
        context.run(action, from: .heading)
        #expect(requests() == [
            .navigate(path: "/home/areas-kitchen", origin: .card),
            .navigate(path: "/home/areas-kitchen", origin: .heading),
        ])

        // Asked about first, it still goes where a heading goes.
        let confirmation = HADashboardActionConfirmation(text: "Go?")
        context.run(.confirmed(action, confirmation), from: .heading)
        guard case let .confirm(request) = requests().last else {
            Issue.record("The action was not asked about")
            return
        }
        context.confirm(request)
        #expect(requests().last == .navigate(path: "/home/areas-kitchen", origin: .heading))
        #expect(DashboardNavigationOrigin.allCases.map(\.rawValue) == ["card", "heading"])
    }

    @Test func whatHasNoNativeVersionIsNamed() {
        #expect(DashboardUnavailableFeature.allCases.map(\.rawValue) == [
            "history_page", "activity_page", "lock_code", "media_browser", "media_join",
            "favorites_edit", "favorites_reset", "favorites_copy", "voice_assistants", "labels",
            "activity_entry", "vacuum_area_mapping", "script_fields",
        ])
    }

    @Test func addingToAnAutomationOrAScriptOpensItsEditorWithTheEntityInIt() {
        #expect(DashboardAddToElement.allCases.map(\.rawValue) == [
            "automation_trigger", "automation_condition", "automation_action", "script_action",
        ])
        #expect(
            DashboardAddToElement.automationTrigger.path(forEntityId: "light.a")
                == "/config/automation/edit/new?add_automation_element=trigger&target_entity_id=light.a"
        )
        #expect(
            DashboardAddToElement.automationCondition.path(forEntityId: "light.a")
                == "/config/automation/edit/new?add_automation_element=condition&target_entity_id=light.a"
        )
        #expect(
            DashboardAddToElement.scriptAction.path(forEntityId: "light.a")
                == "/config/script/edit/new?add_automation_element=action&target_entity_id=light.a"
        )
        #expect(DashboardAddToElement.scriptAction.isScript)
        #expect(!DashboardAddToElement.automationAction.isScript)
    }

    @Test func conditionsAboutTheTimeAreFoundAtAnyDepth() {
        let state = HADashboardCondition.state(entity: "light.a", attribute: nil, state: ["on"], stateNot: nil)
        let time = HADashboardCondition.time(after: "08:00", before: nil, weekdays: [])
        #expect(![state].dependOnTime)
        #expect([state, time].dependOnTime)
        #expect([.and([state, .or([.not([time])])])].dependOnTime)
        #expect(![HADashboardCondition]().dependOnTime)
    }

    @Test func aTimeConditionIsCheckedAgainstTheMomentItIsGiven() throws {
        let (context, _) = context()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let morning = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 9)))
        let night = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 23)))
        let conditions = [HADashboardCondition.time(after: "08:00", before: "22:00", weekdays: [])]
        #expect(conditions.areMet(in: context.conditionContext(viewColumns: nil, now: morning)))
        #expect(!conditions.areMet(in: context.conditionContext(viewColumns: nil, now: night)))
    }
}
