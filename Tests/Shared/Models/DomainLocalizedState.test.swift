import Foundation
import HAKit
@testable import Shared
import SharedTesting
import Testing

@Suite(.isolatedEnvironment)
struct DomainLocalizedStateTests {
    private func makeEntity(entityId: String, state: String) throws -> HAEntity {
        try HAEntity(
            entityId: entityId,
            state: state,
            lastChanged: Date(),
            lastUpdated: Date(),
            attributes: [:],
            context: .init(id: "context", userId: nil, parentId: nil)
        )
    }

    @Test func alarmControlPanelStatesUseTheirDomainTranslation() {
        #expect(Domain.alarmControlPanel.localizedState(for: "armed_home") == "Armed home")
        #expect(Domain.alarmControlPanel.localizedState(for: "armed_away") == "Armed away")
        #expect(Domain.alarmControlPanel.localizedState(for: "disarmed") == "Disarmed")
    }

    @Test func climateHvacModeStateUsesItsDomainTranslation() {
        #expect(Domain.climate.localizedState(for: "heat_cool") == "Heat/Cool")
    }

    @Test func domainTranslationIsScopedToItsDomain() {
        #expect(Domain.sensor.localizedState(for: "armed_home") == "armed_home")
    }

    @Test func unrecognizedStateFallsBackToTheRawState() {
        #expect(Domain.alarmControlPanel.localizedState(for: "armed_spaceship") == "armed_spaceship")
    }

    @Test func domainTranslationWinsOverTheCommonState() {
        #expect(Domain.alert.localizedState(for: "on") == "Active")
        #expect(Domain.light.localizedState(for: "on") == "On")
    }

    @Test func genericStatesStillResolveWithoutADomainTranslation() {
        #expect(Domain.alarmControlPanel.localizedState(for: Domain.State.unknown.rawValue) == "Unknown")
        #expect(Domain.alarmControlPanel.localizedState(for: Domain.State.unavailable.rawValue) == "Unavailable")
    }

    @Test func entityLocalizedStateUsesItsDomainTranslation() throws {
        Current.localized.add(stringProvider: { request in
            request.table == "Core" && request.key == "component::garden_robot::entity_component::_::state::mowing"
                ? "Mowing" : nil
        })
        let alarm = try makeEntity(entityId: "alarm_control_panel.security", state: "armed_home")
        let unmodeled = try makeEntity(entityId: "garden_robot.front_lawn", state: "mowing")

        #expect(alarm.localizedState == "Armed home")
        #expect(unmodeled.localizedState == "Mowing")
    }
}
