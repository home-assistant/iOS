import Shared
import SwiftUI

/// One of an entity screen's buttons in the system's bars. A button that asks before it acts owns
/// its question, so it is shown on the button and nowhere else.
struct WatchEntityBarButton: View {
    let button: WatchEntityButton
    let onAction: (WatchEntityAction) -> Void
    @State private var showsConfirmation = false

    var body: some View {
        Button {
            if case .confirm = button.action {
                showsConfirmation = true
            } else {
                onAction(button.action)
            }
        } label: {
            WatchEntitySymbolLabel(symbol: button.symbol)
        }
        .disabled(!button.isEnabled)
        .tint(button.isOn ? .white : nil)
        .accessibilityLabel(Text(verbatim: button.title))
        .accessibilityAddTraits(button.isOn ? .isSelected : [])
        .confirmationDialog(
            confirmation?.title ?? "",
            isPresented: $showsConfirmation,
            titleVisibility: .visible
        ) {
            Button(role: .destructive) {
                if let confirmation {
                    onAction(.call(confirmation.command))
                }
            } label: {
                Text(verbatim: button.title)
            }
            Button(role: .cancel) {} label: {
                Text(verbatim: L10n.cancelLabel)
            }
        }
    }

    private var confirmation: (title: String, command: WatchEntityCommand)? {
        if case let .confirm(title, command) = button.action {
            return (title, command)
        }
        return nil
    }
}

#Preview {
    WatchEntityBarButton(
        button: .init(symbol: .system(.plus), title: "Increase", action: .refresh),
        onAction: { _ in }
    )
}
