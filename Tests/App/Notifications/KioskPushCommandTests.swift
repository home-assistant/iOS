@testable import HomeAssistant
import SFSafeSymbols
@testable import Shared
import XCTest

final class KioskPushCommandTests: XCTestCase {
    func testParsesKnownCommands() {
        XCTAssertEqual(KioskPushCommand(message: "kiosk_show_screensaver"), .showScreensaver)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_hide_screensaver"), .hideScreensaver)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_show_camera"), .showCamera)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_hide_camera"), .hideCamera)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_set_brightness"), .setBrightness)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_set_volume"), .setVolume)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_set_screensaver_mode"), .setScreensaverMode)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_set_screensaver_brightness"), .setScreensaverBrightness)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_set_keep_screen_on"), .setKeepScreenOn)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_reload"), .reload)
        XCTAssertEqual(KioskPushCommand(message: "kiosk_default"), .defaultDashboard)
    }

    func testParsingTrimsWhitespaceAndIgnoresCase() {
        XCTAssertEqual(KioskPushCommand(message: "  KIOSK_Show_Screensaver \n"), .showScreensaver)
    }

    func testUnknownKioskTokenReturnsNil() {
        XCTAssertNil(KioskPushCommand(message: "kiosk_unknown_command"))
    }

    func testNonKioskMessageReturnsNil() {
        XCTAssertNil(KioskPushCommand(message: "Motion detected"))
    }

    func testIsKioskCommandDetectsPrefix() {
        XCTAssertTrue(KioskPushCommand.isKioskCommand(message: "kiosk_anything"))
        XCTAssertTrue(KioskPushCommand.isKioskCommand(message: "  KIOSK_x"))
        XCTAssertFalse(KioskPushCommand.isKioskCommand(message: "hello"))
    }

    func testRawValuesAreStableTokens() {
        XCTAssertEqual(KioskPushCommand.showScreensaver.rawValue, "kiosk_show_screensaver")
        XCTAssertEqual(KioskPushCommand.hideScreensaver.rawValue, "kiosk_hide_screensaver")
        XCTAssertEqual(KioskPushCommand.showCamera.rawValue, "kiosk_show_camera")
        XCTAssertEqual(KioskPushCommand.hideCamera.rawValue, "kiosk_hide_camera")
        XCTAssertEqual(KioskPushCommand.setBrightness.rawValue, "kiosk_set_brightness")
        XCTAssertEqual(KioskPushCommand.setVolume.rawValue, "kiosk_set_volume")
        XCTAssertEqual(KioskPushCommand.setScreensaverMode.rawValue, "kiosk_set_screensaver_mode")
        XCTAssertEqual(KioskPushCommand.setScreensaverBrightness.rawValue, "kiosk_set_screensaver_brightness")
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.rawValue, "kiosk_set_keep_screen_on")
        XCTAssertEqual(KioskPushCommand.reload.rawValue, "kiosk_reload")
        XCTAssertEqual(KioskPushCommand.defaultDashboard.rawValue, "kiosk_default")
    }

    func testEveryCommandResolvesASymbol() {
        for command in KioskPushCommand.allCases {
            XCTAssertFalse(command.symbol.rawValue.isEmpty, "\(command) has no symbol")
        }
    }

    func testPlatformSupportGuardsHardwareOnlyCommandsOnMac() {
        for command in KioskPushCommand.allCases {
            XCTAssertTrue(command.isSupported(isCatalyst: false), "\(command) should be supported on iOS")
        }

        XCTAssertFalse(KioskPushCommand.setBrightness.isSupported(isCatalyst: true))
        XCTAssertFalse(KioskPushCommand.setVolume.isSupported(isCatalyst: true))
        for command in KioskPushCommand.allCases where command != .setBrightness && command != .setVolume {
            XCTAssertTrue(command.isSupported(isCatalyst: true), "\(command) should be supported on macOS")
        }
    }

    // MARK: - Confirmation toast

    @available(iOS 18, *)
    func testConfirmationToastCarriesTheCommandPresentation() throws {
        let command = KioskPushCommand.showScreensaver
        let toast = try XCTUnwrap(command.confirmationToast(id: "notification-1", settings: KioskSettings()))

        XCTAssertEqual(toast.id, "notification-1")
        XCTAssertEqual(toast.symbol, .moonStarsFill)
        XCTAssertEqual(toast.title, L10n.Kiosk.PushCommand.showScreensaver)
        XCTAssertEqual(toast.message, L10n.Kiosk.PushCommand.subtitle)
    }

    @available(iOS 18, *)
    func testEveryCommandConfirmsItselfByDefault() {
        // Confirmations default to on, so an untouched kiosk keeps the feedback it always had.
        for command in KioskPushCommand.allCases {
            XCTAssertNotNil(
                command.confirmationToast(id: "notification-1", settings: KioskSettings()),
                "\(command) has no confirmation toast"
            )
        }
    }

    @available(iOS 18, *)
    func testNoConfirmationToastWhenConfirmationsAreDisabled() {
        // The command still runs; it just does so without anything appearing on screen.
        let settings = KioskSettings(showRemoteCommandConfirmations: false)
        for command in KioskPushCommand.allCases {
            XCTAssertNil(command.confirmationToast(id: "notification-1", settings: settings))
        }
    }

    // MARK: - Payload level parsing

    func testOnlyLevelCommandsHaveLevelKey() {
        XCTAssertEqual(KioskPushCommand.setBrightness.levelKey, "level")
        XCTAssertEqual(KioskPushCommand.setVolume.levelKey, "volume")
        XCTAssertEqual(KioskPushCommand.setScreensaverBrightness.levelKey, "level")
        XCTAssertNil(KioskPushCommand.showScreensaver.levelKey)
        XCTAssertNil(KioskPushCommand.hideScreensaver.levelKey)
        XCTAssertNil(KioskPushCommand.showCamera.levelKey)
        XCTAssertNil(KioskPushCommand.hideCamera.levelKey)
        XCTAssertNil(KioskPushCommand.setScreensaverMode.levelKey)
    }

    func testScreensaverBrightnessParsesLevel() {
        XCTAssertEqual(
            KioskPushCommand.setScreensaverBrightness.level(from: ["level": 20]) ?? .nan,
            0.2,
            accuracy: 0.0001
        )
        XCTAssertEqual(
            KioskPushCommand.setScreensaverBrightness.level(from: ["level": 0.35]) ?? .nan,
            0.35,
            accuracy: 0.0001
        )
        XCTAssertEqual(
            KioskPushCommand.setScreensaverBrightness.level(from: ["homeassistant": ["level": "80"]]) ?? .nan,
            0.8,
            accuracy: 0.0001
        )
        XCTAssertNil(KioskPushCommand.setScreensaverBrightness.level(from: [:]))
    }

    func testLevelParsesFraction() {
        XCTAssertEqual(KioskPushCommand.setBrightness.level(from: ["level": 0.5]) ?? .nan, 0.5, accuracy: 0.0001)
        XCTAssertEqual(KioskPushCommand.setVolume.level(from: ["volume": 0.25]) ?? .nan, 0.25, accuracy: 0.0001)
    }

    func testLevelParsesPercentage() {
        XCTAssertEqual(KioskPushCommand.setBrightness.level(from: ["level": 75]) ?? .nan, 0.75, accuracy: 0.0001)
        XCTAssertEqual(KioskPushCommand.setVolume.level(from: ["volume": 100]) ?? .nan, 1.0, accuracy: 0.0001)
    }

    func testLevelParsesNumericString() {
        XCTAssertEqual(KioskPushCommand.setBrightness.level(from: ["level": "0.4"]) ?? .nan, 0.4, accuracy: 0.0001)
        XCTAssertEqual(KioskPushCommand.setVolume.level(from: ["volume": "60"]) ?? .nan, 0.6, accuracy: 0.0001)
    }

    func testLevelReadsNestedHomeassistantPayload() {
        XCTAssertEqual(
            KioskPushCommand.setBrightness.level(from: ["homeassistant": ["level": 30]]) ?? .nan,
            0.3,
            accuracy: 0.0001
        )
    }

    func testLevelClampsOutOfRangeValues() {
        XCTAssertEqual(KioskPushCommand.setBrightness.level(from: ["level": 150]) ?? .nan, 1.0, accuracy: 0.0001)
        XCTAssertEqual(KioskPushCommand.setVolume.level(from: ["volume": -10]) ?? .nan, 0.0, accuracy: 0.0001)
    }

    func testLevelReturnsNilWhenMissingOrInvalid() {
        XCTAssertNil(KioskPushCommand.setBrightness.level(from: [:]))
        XCTAssertNil(KioskPushCommand.setBrightness.level(from: ["level": "loud"]))
        XCTAssertNil(KioskPushCommand.setVolume.level(from: ["level": 0.5]))
    }

    func testLevelReturnsNilForValuelessCommands() {
        XCTAssertNil(KioskPushCommand.showScreensaver.level(from: ["level": 0.5]))
        XCTAssertNil(KioskPushCommand.hideCamera.level(from: ["volume": 0.5]))
    }

    // MARK: - Payload screensaver mode parsing

    func testOnlyModeCommandHasModeKey() {
        XCTAssertEqual(KioskPushCommand.setScreensaverMode.modeKey, "mode")
        XCTAssertNil(KioskPushCommand.showScreensaver.modeKey)
        XCTAssertNil(KioskPushCommand.setBrightness.modeKey)
        XCTAssertNil(KioskPushCommand.setScreensaverBrightness.modeKey)
    }

    func testModeParsesKnownModes() {
        XCTAssertEqual(KioskPushCommand.setScreensaverMode.screensaverMode(from: ["mode": "clock"]), .clock)
        XCTAssertEqual(KioskPushCommand.setScreensaverMode.screensaverMode(from: ["mode": "dim"]), .dim)
        XCTAssertEqual(KioskPushCommand.setScreensaverMode.screensaverMode(from: ["mode": "blank"]), .blank)
    }

    func testModeTrimsWhitespaceAndIgnoresCase() {
        XCTAssertEqual(KioskPushCommand.setScreensaverMode.screensaverMode(from: ["mode": "  Clock \n"]), .clock)
        XCTAssertEqual(KioskPushCommand.setScreensaverMode.screensaverMode(from: ["mode": "DIM"]), .dim)
    }

    func testModeReadsNestedHomeassistantPayload() {
        XCTAssertEqual(
            KioskPushCommand.setScreensaverMode.screensaverMode(from: ["homeassistant": ["mode": "blank"]]),
            .blank
        )
    }

    func testModeReturnsNilWhenMissingOrInvalid() {
        XCTAssertNil(KioskPushCommand.setScreensaverMode.screensaverMode(from: [:]))
        XCTAssertNil(KioskPushCommand.setScreensaverMode.screensaverMode(from: ["mode": "off"]))
        XCTAssertNil(KioskPushCommand.setScreensaverMode.screensaverMode(from: ["mode": 3]))
    }

    func testModeReturnsNilForNonModeCommands() {
        XCTAssertNil(KioskPushCommand.showScreensaver.screensaverMode(from: ["mode": "clock"]))
        XCTAssertNil(KioskPushCommand.setBrightness.screensaverMode(from: ["mode": "clock"]))
    }

    // MARK: - Payload enabled parsing

    func testOnlyKeepScreenOnCommandHasEnabledKey() {
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.enabledKey, "enabled")
        XCTAssertNil(KioskPushCommand.showScreensaver.enabledKey)
        XCTAssertNil(KioskPushCommand.setBrightness.enabledKey)
        XCTAssertNil(KioskPushCommand.setScreensaverMode.enabledKey)
    }

    func testEnabledParsesBooleans() {
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": true]), true)
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": false]), false)
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": NSNumber(value: true)]), true)
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": kCFBooleanFalse as Any]), false)
    }

    func testEnabledParsesStrings() {
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": " True \n"]), true)
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": "FALSE"]), false)
    }

    func testEnabledReadsNestedHomeassistantPayload() {
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["homeassistant": ["enabled": true]]), true)
        let nested: [AnyHashable: Any] = ["homeassistant": [AnyHashable("enabled"): "false"] as [AnyHashable: Any]]
        XCTAssertEqual(KioskPushCommand.setKeepScreenOn.isEnabled(from: nested), false)
    }

    func testEnabledReturnsNilWhenMissingOrInvalid() {
        XCTAssertNil(KioskPushCommand.setKeepScreenOn.isEnabled(from: nil))
        XCTAssertNil(KioskPushCommand.setKeepScreenOn.isEnabled(from: [:]))
        XCTAssertNil(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": "on"]))
        XCTAssertNil(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": "1"]))
        XCTAssertNil(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": 1]))
        XCTAssertNil(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": 0]))
        XCTAssertNil(KioskPushCommand.setKeepScreenOn.isEnabled(from: ["enabled": ["nested"]]))
    }

    func testEnabledReturnsNilForOtherCommands() {
        XCTAssertNil(KioskPushCommand.showScreensaver.isEnabled(from: ["enabled": true]))
        XCTAssertNil(KioskPushCommand.setBrightness.isEnabled(from: ["enabled": true]))
    }
}
