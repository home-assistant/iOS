import ObjectMapper
import UniformTypeIdentifiers
import UserNotifications

public extension UNNotificationContent {
    private static let separator: String = "@duplicate_identifier-"

    /// The key an old-style per-action `url` dictionary uses for a plain tap.
    static let fallbackActionIdentifier = "_"

    static func uncombinedAction(from identifier: String) -> String {
        if identifier.contains(separator), let substring = identifier.components(separatedBy: separator).first {
            return substring
        } else {
            return identifier
        }
    }

    static func combinedAction(base: String, appended: String) -> String {
        [base, appended].joined(separator: String(separator))
    }

    var userInfoActionConfigs: [NotificationPayloadAction] {
        let actions = userInfo["actions"] as? [[String: Any]] ?? []

        do {
            return try Mapper<NotificationPayloadAction>()
                .mapArray(JSONArray: actions)
                .reduce(into: []) { result, original in
                    var trailing = (2...).lazy.map(String.init(describing:)).makeIterator()
                    var action = original

                    while result.contains(where: { $0.identifier == action.identifier }) {
                        action.identifier = Self.combinedAction(base: original.identifier, appended: trailing.next()!)
                    }

                    result.append(action)
                }
        } catch {
            return []
        }
    }

    /// The most actions a notification can offer; anything beyond this is dropped by the system.
    static let maxUserInfoActions = 10

    /// The payload's actions as our own model, deduplicated and capped. `userInfoActions` is the
    /// `UNNotificationAction` form of this; the watch needs the model itself so it can tell a
    /// text-input action apart and drive it on its own (see `DynamicNotificationHostingController`).
    var userInfoPayloadActions: [NotificationAction] {
        Array(userInfoActionConfigs.map(NotificationAction.init(action:)).prefix(Self.maxUserInfoActions))
    }

    /// The URL this notification asks the app to open when `actionIdentifier` is chosen, if any.
    ///
    /// An action-specific `url` overrides the notification-wide one; the old-style dictionary form
    /// (`url: {identifier: url}`) is looked up by identifier, where
    /// `fallbackActionIdentifier` covers a plain tap.
    func urlString(forActionIdentifier actionIdentifier: String) -> String? {
        let urlValue = ["url", "uri", "clickAction"].compactMap { userInfo[$0] }.first

        if let action = userInfoActionConfigs.first(
            where: { $0.identifier.lowercased() == actionIdentifier.lowercased() }
        ), let url = action.url {
            // we only allow the action-specific one to override global if it's set
            return url
        } else if let openURLRaw = urlValue as? String {
            // global url [string], always do it if we aren't picking a specific action
            return openURLRaw
        } else if let openURLDictionary = urlValue as? [String: String] {
            // old-style, per-action url -- for before we could define actions in the notification dynamically
            return openURLDictionary.compactMap { key, value -> String? in
                if actionIdentifier == UNNotificationDefaultActionIdentifier,
                   key.lowercased() == Self.fallbackActionIdentifier {
                    return value
                } else if key.lowercased() == actionIdentifier.lowercased() {
                    return value
                } else {
                    return nil
                }
            }.first
        } else {
            return nil
        }
    }

    var userInfoActions: [UNNotificationAction] {
        let payloadActions = userInfoPayloadActions.map(\.action)

        guard payloadActions.isEmpty else {
            return payloadActions
        }

        return Array(NotificationSnoozeAction.enabledActions().prefix(Self.maxUserInfoActions))
    }

    /// Returns whether the attachment at `attachmentURL` is an image, based on the matching
    /// `UNNotificationAttachment` UTI, explicit audiovisual/playlist payload hints, the URL's
    /// filename extension, or image payload `attachment.content-type` hints. Used so audio/video
    /// playback controllers do not claim image attachments when `ImageAttachmentViewController`
    /// fails to open a stale or unreadable attachment URL (allowing the content extension to fall
    /// back to re-downloading it).
    func isImageAttachment(at attachmentURL: URL) -> Bool {
        if let attachment = attachments.first(where: { $0.url == attachmentURL }),
           let attachmentType = UTType(attachment.type) {
            return attachmentType.conforms(to: .image)
        }

        let payloadType = ((userInfo["attachment"] as? [String: Any])?["content-type"] as? String)
            .map { NotificationAttachmentInfo.contentType(for: $0) as String }
            .flatMap { UTType($0) }
        if let payloadType, Self.isPlayableMedia(payloadType) {
            return false
        }

        if let extensionType = Self.urlExtensionType(for: attachmentURL),
           Self.isPlayableMedia(extensionType) || extensionType.conforms(to: .image) {
            return extensionType.conforms(to: .image)
        }

        return payloadType?.conforms(to: .image) ?? false
    }

    private static func isPlayableMedia(_ type: UTType) -> Bool {
        type.conforms(to: .audiovisualContent) || type.conforms(to: .playlist)
    }

    private static func urlExtensionType(for url: URL) -> UTType? {
        url.pathExtension.isEmpty ? nil : UTType(filenameExtension: url.pathExtension)
    }
}
