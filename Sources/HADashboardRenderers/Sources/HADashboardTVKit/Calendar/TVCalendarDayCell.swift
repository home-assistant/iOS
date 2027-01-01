#if os(tvOS)
import SwiftUI

/// One day of a month: its number, and a dot for each calendar with something on it.
struct TVCalendarDayCell: View {
    @Environment(\.dashboardTheme) private var theme
    @FocusState private var isFocused: Bool

    let number: Int
    let colors: [Color]
    let isToday: Bool
    /// Whether it is of the month before or after.
    let isOutside: Bool
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Text(verbatim: "\(number)")
                    .font(.system(size: 31, weight: isToday || isFocused ? .bold : .medium))
                    .foregroundStyle(isFocused ? theme.focusText : theme.color(isToday ? .primary : .primaryText))
                HStack(spacing: 8) {
                    ForEach(Array(colors.enumerated()), id: \.offset) { _, color in
                        Circle()
                            .fill(color)
                            .frame(width: 14, height: 14)
                    }
                }
                .frame(height: 14)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 104)
            .background(
                isFocused ? theme.focusFill : theme.color(.primaryText).opacity(0.05),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .opacity(isOutside && !isFocused ? 0.4 : 1)
            .scaleEffect(isFocused ? 1.08 : 1)
            // One shadow for all of it, not one inside it for each thing on it.
            .compositingGroup()
            .focusShadow(isFocused, opacity: 0.5, radius: 18, y: 10)
        }
        .buttonStyle(TVPlainButtonStyle())
        .focused($isFocused)
        .zIndex(isFocused ? 1 : 0)
        .animation(.easeOut(duration: 0.15), value: isFocused)
        .accessibilityLabel(accessibilityLabel)
    }
}

#Preview {
    TVCalendarDayCell(
        number: 24,
        colors: [.blue, .yellow],
        isToday: true,
        isOutside: false,
        accessibilityLabel: "24 December"
    ) {}
        .frame(width: 140)
        .padding(80)
}
#endif
