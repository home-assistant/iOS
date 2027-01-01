#if os(watchOS)
import SwiftUI

/// What holding an entity asks, for the host to say. Without it, holding one is the same as tapping it.
public struct WatchEntityHoldPrompts {
    /// What holding does, for those who can't: VoiceOver offers it as an action.
    public var label: String
    /// What to ask about an entity, or `nil` when there is nothing to ask about that one.
    public var prompt: @MainActor (_ entityId: String) -> WatchHoldPrompt?

    public init(label: String, prompt: @escaping @MainActor (_ entityId: String) -> WatchHoldPrompt?) {
        self.label = label
        self.prompt = prompt
    }
}

public extension EnvironmentValues {
    @Entry var watchEntityHoldPrompts: WatchEntityHoldPrompts?
}
#endif
