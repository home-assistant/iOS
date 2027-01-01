import HADashboardUIKit
import SwiftUI

public extension View {
    /// Asks a question before something is done, in the system's alert, while `confirmation` is
    /// set: going ahead runs its action; anything else drops it.
    func integrationConfirmation(_ confirmation: Binding<IntegrationConfirmation?>) -> some View {
        modifier(IntegrationConfirmationModifier(confirmation: confirmation))
    }

    /// Says what went wrong, in the system's alert, while `error` is set.
    func integrationError(_ error: Binding<String?>) -> some View {
        modifier(IntegrationErrorModifier(error: error))
    }
}

private struct IntegrationConfirmationModifier: ViewModifier {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Binding var confirmation: IntegrationConfirmation?

    func body(content: Content) -> some View {
        content.alert(
            confirmation?.title ?? "",
            isPresented: Binding(get: { confirmation != nil }, set: {
                if !$0 {
                    confirmation = nil
                }
            }),
            presenting: confirmation
        ) { asked in
            Button(asked.confirm, role: asked.isDestructive ? .destructive : nil) {
                Task {
                    await asked.action()
                }
            }
            Button(asked.dismiss ?? panelStrings.cancelLabel, role: .cancel) {}
        } message: { asked in
            if let text = asked.text {
                Text(text)
            }
        }
    }
}

private struct IntegrationErrorModifier: ViewModifier {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Binding var error: String?

    func body(content: Content) -> some View {
        content.alert(
            panelStrings.errorLabel,
            isPresented: Binding(get: { error != nil }, set: {
                if !$0 {
                    error = nil
                }
            }),
            presenting: error
        ) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }
}
