/// What a message of the notifications subscription says about the notifications it carries:
/// the `type` of the frontend's `PersistentNotificationMessage`.
enum NativeHomeNotificationUpdate: String, CaseIterable {
    /// Every notification there is, sent once when the subscription starts.
    case current
    case added
    case updated
    case removed
}
