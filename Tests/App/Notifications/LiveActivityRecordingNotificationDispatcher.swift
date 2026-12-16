import Foundation
@testable import Shared
import UserNotifications

/// Records the local notifications it is asked to send instead of posting them.
final class LiveActivityRecordingNotificationDispatcher: LocalNotificationDispatcherProtocol, @unchecked Sendable {
    private let lock = NSLock()
    private var recorded: [NotificationIdentifier] = []

    var sentIDs: [NotificationIdentifier] {
        lock.lock()
        defer { lock.unlock() }
        return recorded
    }

    func send(_ notification: LocalNotificationDispatcher.Notification) {
        lock.lock()
        recorded.append(notification.id)
        lock.unlock()
    }

    func reschedule(_ content: UNNotificationContent, after delay: TimeInterval) {}
}
