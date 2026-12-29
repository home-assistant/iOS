import GRDB
@testable import Shared
import XCTest

/// Covers the kiosk sensor enablement sync in `KioskModeManager`, in particular that it never
/// deactivates sensors without an actual kiosk mode transition (issues #5261 / #5306).
///
/// `@MainActor` because the manager delivers its GRDB observation on the main queue and the wait
/// helpers spin the main run loop.
@MainActor
final class KioskModeManagerSensorSyncTests: XCTestCase {
    private var database: DatabaseQueue!
    private var previousDatabase: (() -> DatabaseQueue)!
    private var previousSensors: SensorContainer!
    private var previousServers: ServerManager!

    private let kioskSensorIds = [WebhookSensorId.kioskBrightness, .kioskVolume, .kioskScreensaver]

    override func setUpWithError() throws {
        try super.setUpWithError()

        let database = try DatabaseQueue(path: ":memory:")
        try KioskSettingsTable().createIfNeeded(database: database)
        self.database = database
        previousDatabase = Current.database
        Current.database = { database }
        previousServers = Current.servers
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers
        previousSensors = Current.sensors
        Current.sensors = SensorContainer()

        SensorEnablementStore.resetForTesting()
    }

    override func tearDown() {
        Current.sensors = previousSensors
        Current.servers = previousServers
        Current.database = previousDatabase
        SensorEnablementStore.resetForTesting()
        super.tearDown()
    }

    /// "Any server has it" is already satisfied by a selection that differs between servers, so the
    /// sync has to look at all of them or the ones that disagree never catch up.
    func testTransitionReachesServersWhoseSelectionDiffers() throws {
        let servers = try XCTUnwrap(Current.servers as? FakeServerManager)
        let alreadyOn = try XCTUnwrap(servers.all.first)
        let stillOff = servers.addFake()

        for sensorId in kioskSensorIds {
            Current.sensors.setEnabled(true, forUniqueID: sensorId.rawValue, on: alreadyOn)
        }

        let manager = KioskModeManager()
        try persistKioskSettings(enabled: true)
        waitFor(manager, kioskEnabled: true)

        for sensorId in kioskSensorIds {
            XCTAssertTrue(
                Current.sensors.isEnabled(uniqueID: sensorId.rawValue, for: stillOff),
                "\(sensorId.rawValue) never reached the server it was switched off for"
            )
        }
    }

    func testObservationWithoutTransitionDoesNotDisableUserEnabledSensors() throws {
        // Kiosk mode is off (no persisted settings) and the user has the kiosk sensors enabled.
        for sensorId in kioskSensorIds {
            Current.sensors.setEnabledForAllServers(true, forUniqueID: sensorId.rawValue)
        }

        let manager = KioskModeManager()
        // An unrelated settings change fires the observation (after its initial delivery, which
        // GRDB orders first) while `enabled` stays false the whole time.
        try pumpObservation(of: manager)

        for sensorId in kioskSensorIds {
            XCTAssertTrue(
                Current.sensors.isEnabledForAnyServer(uniqueID: sensorId.rawValue),
                "\(sensorId.rawValue) must stay enabled: no kiosk mode transition happened"
            )
        }
    }

    func testEnablingKioskModeEnablesKioskSensors() throws {
        for sensorId in kioskSensorIds {
            Current.sensors.setEnabledForAllServers(false, forUniqueID: sensorId.rawValue)
        }

        let manager = KioskModeManager()

        try persistKioskSettings(enabled: true)
        waitFor(manager, kioskEnabled: true)

        for sensorId in kioskSensorIds {
            XCTAssertTrue(
                Current.sensors.isEnabledForAnyServer(uniqueID: sensorId.rawValue),
                "\(sensorId.rawValue) must be enabled when kiosk mode turns on"
            )
        }
    }

    func testDisablingKioskModeDisablesKioskSensors() throws {
        try persistKioskSettings(enabled: true)
        for sensorId in kioskSensorIds {
            Current.sensors.setEnabledForAllServers(true, forUniqueID: sensorId.rawValue)
        }

        let manager = KioskModeManager()

        try persistKioskSettings(enabled: false)
        waitFor(manager, kioskEnabled: false)

        for sensorId in kioskSensorIds {
            XCTAssertFalse(
                Current.sensors.isEnabledForAnyServer(uniqueID: sensorId.rawValue),
                "\(sensorId.rawValue) must be disabled when kiosk mode turns off"
            )
        }
    }

    func testRelaunchAfterEnablingAllSensorsKeepsThemEnabled() throws {
        // Regression for #5306: "Enable all sensors" followed by an app relaunch. Each launch
        // creates a fresh manager whose observation fires with its initial value; that delivery
        // must not turn the kiosk sensors back off while kiosk mode stayed off throughout.
        for sensorId in kioskSensorIds {
            Current.sensors.setEnabledForAllServers(true, forUniqueID: sensorId.rawValue)
        }

        let firstLaunch = KioskModeManager()
        try pumpObservation(of: firstLaunch)
        let secondLaunch = KioskModeManager()
        try pumpObservation(of: secondLaunch)

        for sensorId in kioskSensorIds {
            XCTAssertTrue(
                Current.sensors.isEnabledForAnyServer(uniqueID: sensorId.rawValue),
                "\(sensorId.rawValue) must survive relaunches while kiosk mode never changed"
            )
        }
    }

    func testTogglingKioskModeOnMacPreservesPerServerSensorSelections() throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        let servers = try XCTUnwrap(Current.servers as? FakeServerManager)
        let optedInServer = try XCTUnwrap(servers.all.first)
        let optedOutServer = servers.addFake()

        for sensorId in kioskSensorIds {
            Current.sensors.setEnabledForAllServers(false, forUniqueID: sensorId.rawValue)
        }
        Current.sensors.setEnabled(true, forUniqueID: WebhookSensorId.kioskScreensaver.rawValue, on: optedInServer)

        let manager = KioskModeManager()
        try persistKioskSettings(enabled: true)
        waitFor(manager, kioskEnabled: true)

        XCTAssertTrue(
            Current.sensors.isEnabled(uniqueID: WebhookSensorId.kioskScreensaver.rawValue, for: optedInServer)
        )
        XCTAssertFalse(
            Current.sensors.isEnabled(uniqueID: WebhookSensorId.kioskScreensaver.rawValue, for: optedOutServer)
        )
        XCTAssertFalse(Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.kioskBrightness.rawValue))
        XCTAssertFalse(Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.kioskVolume.rawValue))

        try persistKioskSettings(enabled: false)
        waitFor(manager, kioskEnabled: false)

        XCTAssertTrue(
            Current.sensors.isEnabled(uniqueID: WebhookSensorId.kioskScreensaver.rawValue, for: optedInServer)
        )
        XCTAssertFalse(
            Current.sensors.isEnabled(uniqueID: WebhookSensorId.kioskScreensaver.rawValue, for: optedOutServer)
        )
    }

    func testMultiWindowCameraAndScreensaverVisibilityRequiresAllSourcesToClear() {
        let manager = KioskModeManager()
        let firstWindow = NSObject()
        let secondWindow = NSObject()

        manager.setCameraOverlayVisible(true, source: ObjectIdentifier(firstWindow))
        manager.setCameraOverlayVisible(true, source: ObjectIdentifier(secondWindow))
        XCTAssertTrue(manager.isCameraOverlayVisible)

        manager.setCameraOverlayVisible(false, source: ObjectIdentifier(firstWindow))
        XCTAssertTrue(manager.isCameraOverlayVisible)

        manager.setCameraOverlayVisible(false, source: ObjectIdentifier(secondWindow))
        XCTAssertFalse(manager.isCameraOverlayVisible)

        manager.setScreensaverVisible(true, source: ObjectIdentifier(firstWindow))
        manager.setScreensaverVisible(true, source: ObjectIdentifier(secondWindow))
        XCTAssertTrue(manager.isScreensaverVisible)

        manager.setScreensaverVisible(false, source: ObjectIdentifier(firstWindow))
        XCTAssertTrue(manager.isScreensaverVisible)

        manager.setScreensaverVisible(false, source: ObjectIdentifier(secondWindow))
        XCTAssertFalse(manager.isScreensaverVisible)
    }

    // MARK: - Helpers

    private func persistKioskSettings(enabled: Bool) throws {
        try database.write { db in
            var settings = try KioskSettings.fetchOne(db) ?? KioskSettings()
            settings.enabled = enabled
            try settings.insert(db, onConflict: .replace)
        }
    }

    /// Flips an unrelated setting (`keepScreenOn`) and waits until the manager observes it. The
    /// observation delivers values in order, so once this change arrives the initial delivery has
    /// also happened — without `enabled` ever transitioning.
    private func pumpObservation(of manager: KioskModeManager) throws {
        let marker = !manager.settings.keepScreenOn
        try database.write { db in
            var settings = try KioskSettings.fetchOne(db) ?? KioskSettings()
            settings.keepScreenOn = marker
            try settings.insert(db, onConflict: .replace)
        }
        waitUntil("keepScreenOn marker observed") { manager.settings.keepScreenOn == marker }
    }

    private func waitFor(_ manager: KioskModeManager, kioskEnabled: Bool) {
        waitUntil("kiosk enabled == \(kioskEnabled)") { manager.settings.enabled == kioskEnabled }
    }

    private func waitUntil(_ what: String, timeout: TimeInterval = 5, condition: () -> Bool) {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        XCTAssertTrue(condition(), "timed out waiting for \(what)")
    }
}
