import SwiftUI

/// A round button for a corner of the screen, drawn where the system has no bar for one.
struct WatchEntityCornerButton: View {
    let button: WatchEntityButton
    let onAction: (WatchEntityAction) -> Void

    func act() {
        onAction(button.action)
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
