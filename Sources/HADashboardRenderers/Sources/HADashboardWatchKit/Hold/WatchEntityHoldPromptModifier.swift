#if os(watchOS)
import SwiftUI

/// Asks what the host has to ask about an entity when one of the buttons inside is held.
struct WatchEntityHoldPromptModifier: ViewModifier {
    @Environment(\.watchEntityHoldPrompts) private var prompts
    let entityId: String

    func body(content: Content) -> some View {
        if let prompts {
            content.modifier(WatchHoldPromptModifier(label: prompts.label) { prompts.prompt(entityId) })
        } else {
            content
        }
    }
}

public extension View {
    /// Asks what the host has to ask about the entity when it is held, see ``WatchEntityHoldPrompts``.
    func watchHoldPrompt(entityId: String) -> some View {
        modifier(WatchEntityHoldPromptModifier(entityId: entityId))
    }
}
#endif
