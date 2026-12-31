#if os(tvOS)
import SwiftUI

/// An icon in the colour of the card's text.
struct TVCardIcon: View {
    @Environment(\.isCardFocused) private var isFocused
    @Environment(\.dashboardTheme) private var theme

    let icon: MaterialDesignIcons
    var size = TVDashboardMetrics.iconSize

    var body: some View {
        MaterialIcon(icon: icon, size: size)
            .foregroundStyle(isFocused ? theme.focusText : theme.color(.primaryText))
    }
}

#Preview {
    TVCardIcon(icon: .sofaIcon)
}
#endif
