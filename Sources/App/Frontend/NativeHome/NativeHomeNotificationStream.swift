import Foundation
import HADashboardUIKit

/// The server's notifications as its subscription tells them: what there was to begin with,
/// kept up with every message since. The frontend's `NotificationStream`.
struct NativeHomeNotificationStream {
    private var notifications: [String: NativeHomeNotification] = [:]

    /// Takes one message of the subscription.
    ///
    /// - Returns: the notifications there are now, the newest first.
    mutating func apply(_ message: HADashboardValue) -> [NativeHomeNotification] {
        let carried = message["notifications"]?.objectValue ?? [:]
        // A type the app does not know carries notifications to keep, as in the frontend.
        if NativeHomeNotificationUpdate(rawValue: message["type"]?.stringValue ?? "") == .removed {
            carried.keys.forEach { notifications[$0] = nil }
        } else {
            for notification in carried.values.compactMap(NativeHomeNotification.init) {
                notifications[notification.id] = notification
            }
        }
        return sorted
    }

    /// The notifications, the newest first; those of the same moment by their id, so that the
    /// order does not change between two messages.
    var sorted: [NativeHomeNotification] {
        notifications.values.sorted { first, second in
            let firstDate = first.createdAt ?? .distantPast
            let secondDate = second.createdAt ?? .distantPast
            return firstDate == secondDate ? first.id < second.id : firstDate > secondDate
        }
    }
}
