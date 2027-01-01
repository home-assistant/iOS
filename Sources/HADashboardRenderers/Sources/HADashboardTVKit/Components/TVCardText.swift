#if os(tvOS)
import SwiftUI

/// A line of text on a card, dark while the card has focus and is light.
struct TVCardText: View {
    @Environment(\.isCardFocused) private var isFocused
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvIsOnPicture) private var isOnPicture

    let text: String
    var isSecondary = false

    var body: some View {
        Text(text)
            .foregroundStyle(color)
    }

    private var color: Color {
        if isFocused {
            return theme.focusText.opacity(isSecondary ? 0.6 : 1)
        }
        return theme.color(isSecondary && !isOnPicture ? .secondaryText : .primaryText)
    }
}

#Preview {
    VStack {
        TVCardText(text: "Ceiling light")
        TVCardText(text: "60%", isSecondary: true)
    }
}
#endif
