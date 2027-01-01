import Foundation

/// A question a page of an integration's panel asks before it does something, as the frontend's
/// `showConfirmationDialog` asks it: a title, what it says, the word on the button that goes
/// ahead, and whether going ahead cannot be taken back.
public struct IntegrationConfirmation: Identifiable {
    public let id = UUID()
    public let title: String
    public var text: String?
    /// The word on the button that goes ahead (`confirmText`).
    public let confirm: String
    /// The word on the button that drops it (`dismissText`), where it is not "Cancel".
    public var dismiss: String?
    /// Whether the button is drawn as one that destroys (`destructive`).
    public var isDestructive = true
    /// What going ahead does.
    public let action: @MainActor () async -> Void

    public init(
        title: String,
        text: String? = nil,
        confirm: String,
        dismiss: String? = nil,
        isDestructive: Bool = true,
        action: @escaping @MainActor () async -> Void
    ) {
        self.title = title
        self.text = text
        self.confirm = confirm
        self.dismiss = dismiss
        self.isDestructive = isDestructive
        self.action = action
    }
}
