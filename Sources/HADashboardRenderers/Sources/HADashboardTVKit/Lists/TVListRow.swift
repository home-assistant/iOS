#if os(tvOS)
import SwiftUI

/// A row of a list inside a card, which turns light when the remote is on it.
struct TVListRow: View {
    @Environment(\.dashboardTheme) private var theme
    @FocusState private var isFocused: Bool

    let icon: MaterialDesignIcons
    let iconColor: Color
    let title: String
    var subtitle: String?
    var isSubtitleUrgent = false
    /// Whether it is over, and struck through.
    var isDone = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                MaterialIcon(icon: icon, size: 44)
                    .foregroundStyle(isFocused ? theme.focusText : iconColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 28, weight: .medium))
                        .strikethrough(isDone)
                        .foregroundStyle(isFocused ? theme.focusText : theme.color(.primaryText))
                        .opacity(isDone ? 0.55 : 1)
                        .lineLimit(isFocused ? 3 : 1)
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 24))
                            .foregroundStyle(subtitleColor)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .background(
                isFocused ? theme.focusFill : .clear,
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .scaleEffect(isFocused ? 1.03 : 1)
            // One shadow for all of it, not one inside it for each thing on it.
            .compositingGroup()
            .focusShadow(isFocused, opacity: 0.5, radius: 18, y: 10)
        }
        .buttonStyle(TVPlainButtonStyle())
        .focused($isFocused)
        // The rows' own padding, so that their icons line up with the card's title.
        .padding(.horizontal, -18)
        .zIndex(isFocused ? 1 : 0)
        .animation(.easeOut(duration: 0.15), value: isFocused)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isDone ? .isSelected : [])
    }

    private var subtitleColor: Color {
        if isSubtitleUrgent {
            return theme.color(.error)
        }
        return isFocused ? theme.focusText.opacity(0.6) : theme.color(.secondaryText)
    }
}

#Preview {
    TVListRow(icon: .checkboxBlankCircleOutlineIcon, iconColor: .gray, title: "Milk", subtitle: "Today") {}
        .padding(80)
}
#endif
