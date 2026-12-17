import Foundation
@testable import HADashboardUI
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

    @Test func whatHasNoNativeVersionIsNamed() {
        #expect(DashboardUnavailableFeature.allCases.map(\.rawValue) == [
            "add_to", "history_page", "activity_page", "lock_code", "media_browser", "media_join",
        ])
    }

    @Test func onlyTheFeaturesWithANativeViewAreDrawn() {
        let drawn = [
            "light-brightness", "cover-open-close", "target-temperature", "fan-speed", "alarm-modes",
            "lock-commands", "toggle", "trend-graph",
        ]
        for type in drawn {
            #expect(HADashboardCardFeature(type: type).kind.hasNativeView, "\(type)")
        }
        for type in ["climate-hvac-modes", "media-player-playback", "bar-gauge", "custom:fancy-feature"] {
            #expect(!HADashboardCardFeature(type: type).kind.hasNativeView, "\(type)")
        }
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
