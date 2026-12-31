#if os(tvOS)
import SwiftUI

/// A round button with an icon, and what it does under it, as the system's own controls are.
struct TVRoundButton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dashboardTheme) private var theme
    @FocusState private var isFocused: Bool

    let icon: MaterialDesignIcons
    let label: String
    /// What it is filled with while it is on. `nil` for one that is not.
    var tint: Color?
    var size: CGFloat = 116
    /// Whether the label is written under it, rather than only said.
    var showsLabel = true
    /// A button with nothing to do stays, only dimmed: taking it away would move the focus from under the
    /// thumb.
    var isDimmed = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 18) {
                MaterialIcon(icon: icon, size: size * 0.44)
                    .foregroundStyle(isFocused ? theme.focusText : tint == nil ? theme.color(.primaryText) : .black)
                    .opacity(isDimmed ? 0.3 : 1)
                    .frame(width: size, height: size)
                    .background(fill, in: Circle())
                    .scaleEffect(isFocused && !reduceMotion ? 1.12 : 1)
                    .focusShadow(isFocused, opacity: 0.4, radius: 22, y: 14)
                if showsLabel {
                    Text(label)
                        .font(.system(size: 25, weight: .medium))
                        .foregroundStyle(theme.color(isFocused ? .primaryText : .secondaryText))
                        .multilineTextAlignment(.center)
                        .lineLimit(2, reservesSpace: true)
                        .frame(width: size + 56)
                }
            }
        }
        .buttonStyle(TVPlainButtonStyle())
        .focused($isFocused)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isFocused)
        .accessibilityLabel(label)
        .accessibilityAddTraits(tint == nil ? [] : .isSelected)
    }

    private var fill: Color {
        isFocused ? theme.focusFill : tint ?? theme.color(.primaryText).opacity(0.12)
    }
}

#Preview {
    HStack(spacing: 30) {
        TVRoundButton(icon: .powerIcon, label: "Turn off", tint: .yellow) {}
        TVRoundButton(icon: .lockIcon, label: "Lock") {}
    }
    .padding(80)
}
#endif
