import Foundation
import SFSafeSymbols
import Shared
import SwiftUI

enum KioskPushCommand: String, CaseIterable {
    case showScreensaver = "kiosk_show_screensaver"
    case hideScreensaver = "kiosk_hide_screensaver"
    case showCamera = "kiosk_show_camera"
    case hideCamera = "kiosk_hide_camera"
    case setBrightness = "kiosk_set_brightness"
    case setVolume = "kiosk_set_volume"
    case setScreensaverMode = "kiosk_set_screensaver_mode"
    case setScreensaverBrightness = "kiosk_set_screensaver_brightness"
    case keepScreenOn = "kiosk_keep_screen_on"
    case allowScreenSleep = "kiosk_allow_screen_sleep"
    case reload = "kiosk_reload"
    case defaultDashboard = "kiosk_default"

    static let prefix = "kiosk_"

    static func isKioskCommand(message: String) -> Bool {
        normalized(message).hasPrefix(prefix)
    }

    init?(message: String) {
        self.init(rawValue: Self.normalized(message))
    }

    private static func normalized(_ message: String) -> String {
        message.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// The payload key holding this command's numeric level, for commands that take one.
    var levelKey: String? {
        switch self {
        case .setBrightness, .setScreensaverBrightness:
            return "level"
        case .setVolume:
            return "volume"
        case .showScreensaver, .hideScreensaver, .showCamera, .hideCamera, .setScreensaverMode, .keepScreenOn,
             .allowScreenSleep, .reload, .defaultDashboard:
            return nil
        }
    }

    var modeKey: String? {
        switch self {
        case .setScreensaverMode:
            return "mode"
        case .showScreensaver, .hideScreensaver, .showCamera, .hideCamera, .setBrightness, .setVolume,
             .setScreensaverBrightness, .keepScreenOn, .allowScreenSleep, .reload, .defaultDashboard:
            return nil
        }
    }

    /// The command's level from the payload, normalized to `0...1`. Accepts a fraction (`0...1`) or a
    /// percentage (`1...100`), as a number or numeric string, at the top level or under `homeassistant`.
    func level(from userInfo: [AnyHashable: Any]?) -> Float? {
        guard let levelKey, let userInfo,
              let raw = Self.numericValue(forKey: levelKey, in: userInfo) else {
            return nil
        }
        let fraction = raw > 1 ? raw / 100 : raw
        return Float(min(max(fraction, 0), 1))
    }

    private static func numericValue(forKey key: String, in userInfo: [AnyHashable: Any]) -> Double? {
        if let value = numericValue(userInfo[key]) {
            return value
        }
        if let homeassistant = userInfo["homeassistant"] as? [String: Any],
           let value = numericValue(homeassistant[key]) {
            return value
        }
        if let homeassistant = userInfo["homeassistant"] as? [AnyHashable: Any],
           let value = numericValue(homeassistant[key]) {
            return value
        }
        return nil
    }

    private static func numericValue(_ value: Any?) -> Double? {
        switch value {
        case let number as NSNumber:
            return number.doubleValue
        case let string as String:
            return Double(string)
        default:
            return nil
        }
    }

    func screensaverMode(from userInfo: [AnyHashable: Any]?) -> KioskScreensaverMode? {
        guard let modeKey, let userInfo,
              let raw = Self.stringValue(forKey: modeKey, in: userInfo) else {
            return nil
        }
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return KioskScreensaverMode(rawValue: normalized)
    }

    private static func stringValue(forKey key: String, in userInfo: [AnyHashable: Any]) -> String? {
        if let value = userInfo[key] as? String {
            return value
        }
        if let homeassistant = userInfo["homeassistant"] as? [String: Any],
           let value = homeassistant[key] as? String {
            return value
        }
        if let homeassistant = userInfo["homeassistant"] as? [AnyHashable: Any],
           let value = homeassistant[key] as? String {
            return value
        }
        return nil
    }

    var localizedString: String {
        switch self {
        case .showScreensaver:
            return L10n.Kiosk.PushCommand.showScreensaver
        case .hideScreensaver:
            return L10n.Kiosk.PushCommand.hideScreensaver
        case .showCamera:
            return L10n.Kiosk.PushCommand.showCamera
        case .hideCamera:
            return L10n.Kiosk.PushCommand.hideCamera
        case .setBrightness:
            return L10n.Kiosk.PushCommand.setBrightness
        case .setVolume:
            return L10n.Kiosk.PushCommand.setVolume
        case .setScreensaverMode:
            return L10n.Kiosk.PushCommand.setScreensaverMode
        case .setScreensaverBrightness:
            return L10n.Kiosk.PushCommand.setScreensaverBrightness
        case .keepScreenOn:
            return L10n.Kiosk.PushCommand.keepScreenOn
        case .allowScreenSleep:
            return L10n.Kiosk.PushCommand.allowScreenSleep
        case .reload:
            return L10n.Kiosk.PushCommand.reload
        case .defaultDashboard:
            return L10n.Kiosk.PushCommand.defaultDashboard
        }
    }

    var localizedSubtitle: String {
        L10n.Kiosk.PushCommand.subtitle
    }

    var symbol: SFSymbol {
        switch self {
        case .showScreensaver:
            return .moonStarsFill
        case .hideScreensaver:
            return .sunMaxFill
        case .showCamera:
            return .videoFill
        case .hideCamera:
            return .videoSlashFill
        case .setBrightness:
            return .sunMax
        case .setVolume:
            return .speakerWave3Fill
        case .setScreensaverMode:
            return .moonStars
        case .setScreensaverBrightness:
            return .sunMinFill
        case .keepScreenOn:
            return .lockSlashFill
        case .allowScreenSleep:
            return .moonZzzFill
        case .reload:
            return .arrowClockwise
        case .defaultDashboard:
            return .houseFill
        }
    }

    /// The toast confirming this command ran, or `nil` when the kiosk is set to take commands
    /// silently. The command itself runs either way — this is only its visual confirmation.
    @available(iOS 18, *)
    func confirmationToast(id: String, settings: KioskSettings) -> Toast? {
        guard settings.showRemoteCommandConfirmations else { return nil }
        return Toast(
            id: id,
            symbol: symbol,
            symbolForegroundStyle: (symbolForegroundStyle.primary, symbolForegroundStyle.secondary),
            title: localizedString,
            message: localizedSubtitle
        )
    }

    var symbolForegroundStyle: (primary: Color, secondary: Color) {
        switch self {
        case .showScreensaver:
            return (.white, .indigo)
        case .hideScreensaver:
            return (.white, .orange)
        case .showCamera:
            return (.white, .blue)
        case .hideCamera:
            return (.white, .gray)
        case .setBrightness:
            return (.white, .yellow)
        case .setVolume:
            return (.white, .teal)
        case .setScreensaverMode:
            return (.white, .purple)
        case .setScreensaverBrightness:
            return (.white, .indigo)
        case .keepScreenOn:
            return (.white, .orange)
        case .allowScreenSleep:
            return (.white, .indigo)
        case .reload:
            return (.white, .green)
        case .defaultDashboard:
            return (.white, .teal)
        }
    }
}
