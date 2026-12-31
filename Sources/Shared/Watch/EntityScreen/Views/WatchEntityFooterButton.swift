import SwiftUI

/// The one text button a screen may need at its bottom edge: Disarm, Install.
struct WatchEntityFooterButton: View {
    let button: WatchEntityButton
    let onAction: (WatchEntityAction) -> Void

    func act() {
        onAction(button.action)
    }

    var body: some View {
        Button(action: act) {
            Text(verbatim: button.title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(Color.black.opacity(0.82), in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!button.isEnabled)
    }
}

#Preview {
    WatchEntityFooterButton(
        button: .init(symbol: .system(.lockOpenFill), title: "Disarm", action: .refresh),
        onAction: { _ in }
    )
    .padding()
    .background(.green)
}
