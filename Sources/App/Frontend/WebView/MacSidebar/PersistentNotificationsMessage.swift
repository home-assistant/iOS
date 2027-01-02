import Foundation
#if os(iOS)
import HADashboardUIKit
#endif
import HAKit
import Shared

/// One event of the `persistent_notification/subscribe` stream: a full snapshot (`current`) or an
/// incremental change (`added`, `updated`, `removed`) keyed by notification id.
struct PersistentNotificationsMessage: HADataDecodable, Equatable {
    enum ChangeType: String {
        case current
        case added
        case updated
        case removed
        case unknown
    }

    var type: ChangeType
    var notificationIds: Set<String>
    #if os(iOS)
    /// The event as the server sent it, for whoever lists the notifications and not only counts them.
    var content: HADashboardValue
    #endif

    init(data: HAData) throws {
        let rawType: String = try data.decode("type")
        self.type = ChangeType(rawValue: rawType) ?? .unknown
        let notifications: [String: Any] = data.decode("notifications", fallback: [:])
        self.notificationIds = Set(notifications.keys)
        #if os(iOS)
        self.content = HADashboardValue(data: data)
        #endif
    }

    func apply(to current: Set<String>) -> Set<String> {
        switch type {
        case .current:
            return notificationIds
        case .added, .updated:
            return current.union(notificationIds)
        case .removed:
            return current.subtracting(notificationIds)
        case .unknown:
            return current
        }
    }
}
