import SFSafeSymbols
import SwiftUI

/// One key of the keypad an alarm's code is typed on.
struct WatchEntityKeypadKey: View {
    let key: WatchEntityCodeEntry.Key
    let isEnabled: Bool
    let onKey: (WatchEntityCodeEntry.Key) -> Void

    func act() {
        onKey(key)
    }

    var body: some View {
        Button(action: act) {
            label
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }

    @ViewBuilder
    private var label: some View {
        switch key {
        case let .digit(digit):
            Text(verbatim: "\(digit)").font(.system(size: 24, weight: .medium))
        case .delete:
            Image(systemSymbol: .deleteLeft)
                .font(.system(size: 18, weight: .semibold))
                .accessibilityLabel(Text(verbatim: L10n.delete))
        case .submit:
            Image(systemSymbol: .checkmark)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.green)
                .accessibilityLabel(Text(verbatim: L10n.doneLabel))
        }
    }
}

#Preview {
    WatchEntityKeypadKey(key: .digit(5), isEnabled: true, onKey: { _ in })
}
