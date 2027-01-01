#if os(tvOS)
import SwiftUI

/// One choice of a few in a row: a range of time, a kind of period.
struct TVPill: View {
    @Environment(\.dashboardTheme) private var theme
    @FocusState private var isFocused: Bool

    let title: String
    var icon: MaterialDesignIcons?
    var isSelected = false
    /// What it is called, for one that is only an icon.
    var accessibilityLabel: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let icon {
                    MaterialIcon(icon: icon, size: 30)
                }
                if !title.isEmpty {
                    Text(title)
                        .font(.system(size: 27, weight: isSelected || isFocused ? .semibold : .medium))
                }
            }
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(isFocused ? theme.focusText : theme.color(isSelected ? .primaryText : .secondaryText))
            .padding(.horizontal, 30)
            .frame(height: 62)
            .background(
                isFocused ? theme.focusFill : theme.color(.primaryText).opacity(isSelected ? 0.24 : 0.1),
                in: Capsule()
            )
            .scaleEffect(isFocused ? 1.08 : 1)
            .compositingGroup()
            .focusShadow(isFocused, opacity: 0.35, radius: 16, y: 8)
        }
        .buttonStyle(TVPlainButtonStyle())
        .focused($isFocused)
        .animation(.easeOut(duration: 0.18), value: isFocused)
        .accessibilityLabel(accessibilityLabel ?? title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack(spacing: 20) {
        TVPill(title: "6 hours") {}
        TVPill(title: "24 hours", isSelected: true) {}
    }
    .padding(80)
}
#endif
