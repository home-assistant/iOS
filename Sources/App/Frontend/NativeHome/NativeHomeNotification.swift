import Foundation
import HADashboardUIKit

/// One of the server's notifications to its users: the frontend's `PersistentNotification`.
struct NativeHomeNotification: Identifiable, Equatable {
    let id: String
    let title: String?
    /// The message, which may be Markdown.
    let message: String
    let createdAt: Date?

    /// - Parameter value: a notification as `persistent_notification/subscribe` sends it.
    init?(_ value: HADashboardValue) {
        guard let id = value["notification_id"]?.stringValue else {
            return nil
        }
        self.id = id
        let title = value["title"]?.stringValue
        self.title = title?.isEmpty == false ? title : nil
        self.message = value["message"]?.stringValue ?? ""
        self.createdAt = value["created_at"]?.stringValue.flatMap(Self.date(from:))
    }

    /// A moment the server writes with or without fractions of a second.
    private static func date(from text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }
}
