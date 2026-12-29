import Shared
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

    private static let checkmarkSize = CGSize(width: 36, height: 36)

    let title: String
    var value: String?
    /// Drawn in the colour of the text.
    var icon: UIImage?
    /// Whether it is the one chosen of several.
    var isSelected = false
    var action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) { row }
                .buttonStyle(TVSettingsRowButtonStyle())
                .focused($isFocused)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
        } else {
            row
                .focusable()
                .focused($isFocused)
                .accessibilityElement(children: .combine)
        }
    }

    private var row: some View {
        HStack(spacing: 24) {
            if let icon {
                Image(uiImage: icon)
                    .renderingMode(.template)
                    .accessibilityHidden(true)
            }
            Text(title)
            Spacer(minLength: 0)
            if isSelected {
                Image(uiImage: MaterialDesignIcons.checkIcon.image(ofSize: Self.checkmarkSize, color: .white))
                    .renderingMode(.template)
                    .accessibilityHidden(true)
            }
            if let value {
                Text(value)
                    .foregroundStyle(isFocused ? Color.black.opacity(0.6) : .secondary)
            }
        }
        .font(.system(size: 31, weight: .medium))
        .lineLimit(1)
        .foregroundStyle(isFocused ? Color.black : .primary)
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, minHeight: 76)
        .background(
            isFocused ? Color.white : .primary.opacity(0.1),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .scaleEffect(isFocused && !reduceMotion ? 1.03 : 1)
        .compositingGroup()
        .shadow(color: .black.opacity(isFocused ? 0.4 * shadowStrength : 0), radius: 20, y: 12 * shadowStrength)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isFocused)
    }

    /// Black shows far more on a light page than on a dark one, so a light page gets half of it, as under a
    /// dashboard's cards.
    private var shadowStrength: Double {
        colorScheme == .light ? 0.5 : 1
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
