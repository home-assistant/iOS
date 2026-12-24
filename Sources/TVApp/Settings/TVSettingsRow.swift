import SwiftUI

/// A row of the TV's settings, as in the system's own: what it is about, and what it says at the other
/// end.
///
/// Every row takes focus, so that the remote goes through them one by one. Only one with an action does
/// something when it is selected.
struct TVSettingsRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var isFocused: Bool

    let title: String
    var value: String?
    var action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) { row }
                .buttonStyle(TVSettingsRowButtonStyle())
                .focused($isFocused)
        } else {
            row
                .focusable()
                .focused($isFocused)
                .accessibilityElement(children: .combine)
        }
    }

    private var row: some View {
        HStack(spacing: 24) {
            Text(title)
            Spacer(minLength: 0)
            if let value {
                Text(value)
                    .foregroundStyle(isFocused ? focusedText.opacity(0.6) : .secondary)
            }
        }
        .font(.system(size: 31, weight: .medium))
        .lineLimit(1)
        .foregroundStyle(isFocused ? focusedText : .primary)
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, minHeight: 76)
        .background(
            isFocused ? focusedFill : .primary.opacity(0.1),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .scaleEffect(isFocused && !reduceMotion ? 1.03 : 1)
        .shadow(color: .black.opacity(isFocused ? 0.4 : 0), radius: 20, y: 12)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isFocused)
    }

    /// The opposite of the page, as on the dashboards.
    private var focusedFill: Color {
        colorScheme == .dark ? .white : Color(white: 0.11)
    }

    private var focusedText: Color {
        colorScheme == .dark ? .black : .white
    }
}

#Preview {
    VStack(spacing: 14) {
        TVSettingsRow(title: "Name", value: "Home")
        TVSettingsRow(title: "Sign out") {}
    }
    .frame(width: 800)
    .preferredColorScheme(.dark)
}
