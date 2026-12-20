import Foundation

/// How full a battery is, in the frontend's three bands, with the icon of its level: the frontend's
/// `batteryStateColorProperty` and `batteryLevelIcon`.
public enum BatteryLevel: String, CaseIterable, Sendable {
    case high
    case medium
    case low

    /// The band of a level written as the server writes it, `nil` when it is not a number.
    public init?(level: String) {
        guard let value = Double(level) else {
            return nil
        }
        self = value >= 70 ? .high : value >= 30 ? .medium : .low
    }

    /// The battery icon of a level: its tenth, an alert at five or under, a question mark for what
    /// is not a number.
    public static func icon(level: String) -> MaterialDesignIcons {
        guard let value = Double(level) else {
            return level == "off" ? .batteryIcon : level == "on" ? .batteryAlertIcon : .batteryUnknownIcon
        }
        if value <= 5 {
            return .batteryAlertVariantOutlineIcon
        }
        let tenth = Int((value / 10).rounded()) * 10
        return tenth >= 100
            ? .batteryIcon
            : MaterialDesignIcons(serversideValueNamed: "mdi:battery-\(tenth)", fallback: .batteryUnknownIcon)
    }
}
