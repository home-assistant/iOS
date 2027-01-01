#if os(watchOS)
/// What is asked when a tile or a row is held.
public struct WatchHoldPrompt {
    public var title: String
    /// What there is to choose from. Empty when there is only something to say, and nothing to do.
    public var actions: [WatchHoldPromptAction]
    public var cancelLabel: String

    public init(title: String, actions: [WatchHoldPromptAction] = [], cancelLabel: String) {
        self.title = title
        self.actions = actions
        self.cancelLabel = cancelLabel
    }
}
#endif
