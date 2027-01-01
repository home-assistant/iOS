import SwiftUI

extension View {
    /// Says what went wrong in an alert with one button, until it is dismissed: what a page of
    /// this folder shows when the server refuses what it asked.
    func systemPagesFailureAlert(_ failure: Binding<String?>) -> some View {
        modifier(SystemPagesFailureAlert(failure: failure))
    }
}

private struct SystemPagesFailureAlert: ViewModifier {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Binding var failure: String?

    func body(content: Content) -> some View {
        content.alert(
            panelStrings.errorLabel,
            isPresented: Binding(get: { failure != nil }, set: { isPresented in
                if !isPresented {
                    failure = nil
                }
            }),
            presenting: failure
        ) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }
}
