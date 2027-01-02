import Foundation
import SharedPush
import UserNotifications
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

public enum NotificationSenderParser {
    public static func parse(from content: UNNotificationContent) -> NotificationSenderInfo? {
        // Communication notifications display the sender name in place of the title,
        // so fall back to the app name for notifications sent without one. Hardcoded
        // rather than read from CFBundleDisplayName because this runs inside the
        // notification extensions, where Bundle.main reports the extension's own
        // display name (e.g. "APNSAttachmentService"), not the app's.
        let senderName = content.title.isEmpty ? "Home Assistant" : content.title

        let userInfo = content.userInfo
        let nestedData = userInfo["data"] as? [String: Any]

        func value(forKey key: String) -> Any? {
            userInfo[key] ?? nestedData?[key]
        }

        if let urlString = value(forKey: NotificationPayloadKey.iconURL.rawValue) as? String,
           !urlString.isEmpty,
           let url = URL(string: urlString) {
            return NotificationSenderInfo(
                source: .iconURL(url, needsAuth: urlString.hasPrefix("/")),
                senderName: senderName
            )
        }

        if let mdiName = value(forKey: NotificationPayloadKey.notificationIcon.rawValue) as? String,
           !mdiName.isEmpty {
            let colorString = value(forKey: NotificationPayloadKey.color.rawValue) as? String
            let iconColorString = value(forKey: NotificationPayloadKey.notificationIconColor.rawValue) as? String
            let background = colorString.flatMap(Self.color(fromHex:))
                ?? AppConstants.tintColor
            let foreground = iconColorString.flatMap(Self.color(fromHex:))
                ?? .white
            return NotificationSenderInfo(
                source: .mdi(
                    name: mdiName,
                    background: background,
                    foreground: foreground,
                    colorString: colorString,
                    iconColorString: iconColorString
                ),
                senderName: senderName
            )
        }

        return nil
    }

    private static func color(fromHex hex: String) -> UIColor? {
        UIColor(rgbaString: hex)
    }
}
