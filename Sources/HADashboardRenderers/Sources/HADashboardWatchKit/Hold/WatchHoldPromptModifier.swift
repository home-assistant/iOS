#if os(watchOS)
import SwiftUI
import WatchKit

/// Asks about an entity when one of the buttons inside is held. The buttons have to be
/// ``SwiftUI/View/watchHoldableButtonStyle()``.
struct WatchHoldPromptModifier: ViewModifier {
    @Environment(\.watchEntityHoldPrompts) private var prompts
    /// Kept while the dialog goes away, which still shows it.
    @State private var prompt: WatchHoldPrompt?
    @State private var isPresented = false
    let entityId: String

    func body(content: Content) -> some View {
        if let prompts {
            content
                .environment(\.watchHoldAction) { hold(prompts) }
                .accessibilityAction(named: Text(verbatim: prompts.label)) { hold(prompts) }
                .confirmationDialog(
                    Text(verbatim: prompt?.title ?? ""),
                    isPresented: $isPresented,
                    titleVisibility: .visible,
                    presenting: prompt
                ) { prompt in
                    if let confirmLabel = prompt.confirmLabel {
                        Button(confirmLabel) { prompt.onConfirm() }
                    }
                    Button(prompt.cancelLabel, role: .cancel) {}
                }
        } else {
            content
        }
    }

    private func hold(_ prompts: WatchEntityHoldPrompts) {
        guard let prompt = prompts.prompt(entityId) else {
            return
        }
        WKInterfaceDevice.current().play(.click)
        self.prompt = prompt
        isPresented = true
    }
}

public extension View {
    /// Asks what the host has to ask about the entity when it is held, see ``WatchEntityHoldPrompts``.
    func watchHoldPrompt(entityId: String) -> some View {
        modifier(WatchHoldPromptModifier(entityId: entityId))
    }
}
#endif
