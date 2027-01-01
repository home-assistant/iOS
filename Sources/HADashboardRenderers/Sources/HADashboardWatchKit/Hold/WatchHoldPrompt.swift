#if os(watchOS)
/// What is asked when a tile or a row is held.
public struct WatchHoldPrompt {
    public var title: String
    /// What the button that goes ahead says. `nil` when there is only something to say, and nothing to do.
    public var confirmLabel: String?
    public var cancelLabel: String
    public var onConfirm: @MainActor () -> Void

    public init(
        title: String,
        confirmLabel: String? = nil,
        cancelLabel: String,
        onConfirm: @escaping @MainActor () -> Void = {}
    ) {
        self.title = title
        self.confirmLabel = confirmLabel
        self.cancelLabel = cancelLabel
        self.onConfirm = onConfirm
    }
}
#endif
