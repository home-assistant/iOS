/// What can be done to the server's notifications, by the name of the action that does it.
enum NativeHomeNotificationAction: String, CaseIterable {
    case dismiss
    case dismissAll = "dismiss_all"

    /// The domain these actions belong to.
    static let domain = "persistent_notification"
}
