import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// When an alert entity counts as alerting, and how serious it is.
struct SecurityAlertEntitySeverityTests {
    @Test(arguments: [
        ("alarm_control_panel.home", ["triggered"]),
        ("cover.garage_door", ["open"]),
        ("lock.front", ["jammed", "unlocked", "open"]),
        ("binary_sensor.smoke", ["on"]),
        ("switch.siren", ["on"]),
    ])
    func eachDomainAlertsInItsOwnStates(entityId: String, states: [String]) {
        #expect(SecurityAlertEntity.activeStates(for: entityId) == states)
    }

    @Test func anAlertIsActiveOnlyInOneOfThoseStates() {
        let lock = SecurityAlertEntity(entity: "lock.front")
        #expect(lock.isActive(state: "unlocked"))
        #expect(!lock.isActive(state: "locked"))
        #expect(!lock.isActive(state: nil))
    }

    @Test func theUsersSeverityWins() {
        let alert = SecurityAlertEntity(entity: "binary_sensor.smoke", severity: .warning)
        #expect(alert.resolvedSeverity(deviceClass: "smoke", entityExists: true) == .warning)
    }

    @Test(arguments: ["carbon_monoxide", "gas", "glass_break", "moisture", "safety", "smoke"])
    func aDangerSensorIsAnAlert(deviceClass: String) {
        let alert = SecurityAlertEntity(entity: "binary_sensor.sensor")
        #expect(alert.resolvedSeverity(deviceClass: deviceClass, entityExists: true) == .alert)
    }

    @Test func everythingElseIsAWarning() {
        #expect(SecurityAlertEntity(entity: "binary_sensor.door")
            .resolvedSeverity(deviceClass: "door", entityExists: true) == .warning)
        #expect(SecurityAlertEntity(entity: "binary_sensor.door")
            .resolvedSeverity(deviceClass: nil, entityExists: true) == .warning)
        #expect(SecurityAlertEntity(entity: "lock.front")
            .resolvedSeverity(deviceClass: nil, entityExists: true) == .warning)
        #expect(SecurityAlertEntity(entity: "alarm_control_panel.home")
            .resolvedSeverity(deviceClass: nil, entityExists: true) == .alert)
    }

    @Test func anAlertForAnEntityThatIsGoneIsAWarning() {
        let alert = SecurityAlertEntity(entity: "alarm_control_panel.gone")
        #expect(alert.resolvedSeverity(in: FixtureHome.snapshot) == .warning)
        #expect(SecurityAlertEntity(entity: "binary_sensor.hallway_smoke").resolvedSeverity(in: FixtureHome.snapshot)
            == .alert)
    }
}
