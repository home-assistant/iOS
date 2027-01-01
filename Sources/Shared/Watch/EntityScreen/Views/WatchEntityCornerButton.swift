import SwiftUI

/// A round button for a corner of the screen, drawn where the system has no bar for one.
struct WatchEntityCornerButton: View {
    let button: WatchEntityButton
    let onAction: (WatchEntityAction) -> Void
    @State private var showsConfirmation = false

    /// The call a button that asks first makes once the answer is yes.
    var confirmation: (title: String, command: WatchEntityCommand)? {
        if case let .confirm(title, command) = button.action {
            return (title, command)
        }
        return nil
    }

    func act() {
        if confirmation != nil {
            showsConfirmation = true
        } else {
            onAction(button.action)
        }
    }

    func confirmed() {
        if let confirmation {
            onAction(.call(confirmation.command))
        }
    }

    var body: some View {
        Button(action: act) {
            WatchEntitySymbolView(symbol: button.symbol, size: 16)
                .foregroundStyle(button.isOn ? Color.black : Color.white)
                .frame(width: 36, height: 36)
                .background(
                    button.isOn ? AnyShapeStyle(Color.white) : AnyShapeStyle(Color(white: 0.5).opacity(0.45)),
                    in: Circle()
                )
        }
        .buttonStyle(.plain)
        .disabled(!button.isEnabled)
        .opacity(button.isEnabled ? 1 : 0.4)
        .accessibilityLabel(Text(verbatim: button.title))
        .accessibilityAddTraits(button.isOn ? .isSelected : [])
        // On the button itself, so the question is asked where it was pressed.
        .confirmationDialog(confirmation?.title ?? "", isPresented: $showsConfirmation, titleVisibility: .visible) {
            Button(role: .destructive, action: confirmed) {
                Text(verbatim: button.title)
            }
            Button(role: .cancel, action: {}) {
                Text(verbatim: L10n.cancelLabel)
            }
        }
    }
}

#Preview {
    HStack {
        WatchEntityCornerButton(
            button: .init(symbol: .system(.minus), title: "Lower", action: .refresh),
            onAction: { _ in }
        )
        WatchEntityCornerButton(
            button: .init(symbol: .system(.arrowLeftAndRight), title: "Oscillate", isOn: true, action: .refresh),
            onAction: { _ in }
        )
    }
    .padding()
    .background(.orange)
}
