#if os(watchOS)
import SwiftUI
import WatchKit

/// Asks something when one of the buttons inside is held. The buttons have to be
/// ``SwiftUI/View/watchHoldableButtonStyle()``, and a row without one ``SwiftUI/View/watchHoldable()``.
struct WatchHoldPromptModifier: ViewModifier {
    /// Kept while the dialog goes away, which still shows it.
    @State private var prompt: WatchHoldPrompt?
    @State private var isPresented = false
    /// What holding does, for those who can't: VoiceOver offers it as an action. `nil` has VoiceOver offer
    /// what there is to choose from instead.
    var label: String?
    /// What to ask, or `nil` when there is nothing to ask.
    let makePrompt: @MainActor () -> WatchHoldPrompt?

    func body(content: Content) -> some View {
        content
            .environment(\.watchHoldAction) { hold() }
            .accessibilityActions {
                if let label {
                    Button(label) { hold() }
                } else if let prompt = makePrompt() {
                    buttons(of: prompt)
                }
            }
            .confirmationDialog(
                Text(verbatim: prompt?.title ?? ""),
                isPresented: $isPresented,
                titleVisibility: .visible,
                presenting: prompt
            ) { prompt in
                buttons(of: prompt)
                Button(prompt.cancelLabel, role: .cancel) {}
            }
    }

    private func buttons(of prompt: WatchHoldPrompt) -> some View {
        ForEach(Array(prompt.actions.enumerated()), id: \.offset) { _, action in
            Button(action.label, role: action.role) { action.perform() }
        }
    }

    private func hold() {
        guard let prompt = makePrompt() else {
            return
        }
        WKInterfaceDevice.current().play(.click)
        self.prompt = prompt
        isPresented = true
    }
}

public extension View {
    /// Asks this when one of the buttons inside is held, whatever the row is about.
    func watchHoldPrompt(_ prompt: @escaping @MainActor () -> WatchHoldPrompt?) -> some View {
        modifier(WatchHoldPromptModifier(makePrompt: prompt))
    }
}
#endif
