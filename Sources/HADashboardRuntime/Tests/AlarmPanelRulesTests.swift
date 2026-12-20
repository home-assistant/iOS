@testable import HADashboardRuntime
import HAKit
import Testing

/// What an alarm panel card offers for its alarm.
struct AlarmPanelRulesTests {
    @Test func aDisarmedAlarmOffersHomeAndAwayAsFarAsItSupportsThem() throws {
        // Arm home (1) and arm night (4) only.
        let alarm = try #require(Fixtures.entity("alarm_control_panel.home", "disarmed", ["supported_features": 1 | 4]))
        #expect(AlarmPanelRules(entity: alarm, states: nil).modes == [.armedHome])
        // The card's own list is taken as it is.
        #expect(AlarmPanelRules(entity: alarm, states: [.armNight, .armAway, .unknown]).modes == [
            .armedNight, .armedAway,
        ])
    }

    @Test func anArmedAlarmOffersOnlyToDisarmAndAskedForDigitsShowsTheKeypad() throws {
        let alarm = try #require(Fixtures.entity("alarm_control_panel.home", "armed_away", [
            "supported_features": 3, "code_format": "number",
        ]))
        let rules = AlarmPanelRules(entity: alarm, states: nil)
        #expect(rules.modes == [.disarmed])
        #expect(rules.showsKeypad)

        let text = try #require(Fixtures.entity("alarm_control_panel.home", "disarmed", ["code_format": "text"]))
        #expect(!AlarmPanelRules(entity: text, states: nil).showsKeypad)
    }

    @Test func theCodeIsSentOnlyWhenOneWasTyped() {
        #expect(AlarmPanelRules.data(code: "").isEmpty)
        #expect(AlarmPanelRules.data(code: "1234") == ["code": .string("1234")])
        #expect(AlarmPanelRules.defaultStates == [.armHome, .armAway])
    }
}
