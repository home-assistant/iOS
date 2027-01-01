#if os(tvOS)
import SwiftUI

/// The background of a card that only shows something.
///
/// It takes focus all the same: a page scrolls to whatever has it, so a card the remote could not stop
/// on might never come on screen, and would be a hole in the way to those beyond it.
struct TVPanel<Content: View>: View {
    @Environment(\.dashboardTheme) private var theme
    @FocusState private var isFocused: Bool

    @ViewBuilder let content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TVDashboardMetrics.cornerRadius, style: .continuous)
        content
            .padding(TVDashboardMetrics.cardPadding)
            .frame(maxWidth: .infinity, minHeight: TVDashboardMetrics.rowHeight, alignment: .leading)
            .background { TVCardBackground() }
            // An outline rather than the lift of a card that does something when it is selected.
            .overlay { shape.strokeBorder(theme.focusFill.opacity(isFocused ? 0.8 : 0), lineWidth: 4) }
            // On a light theme the outline is as white as the card, and it is lifted instead.
            // One shadow for all of it, not one inside it for each thing on it.
            .compositingGroup()
            .focusShadow(isFocused && !theme.isDark)
            .scaleEffect(isFocused && !theme.isDark ? TVDashboardMetrics.borderedScale : 1)
            .focusable()
            .focused($isFocused)
            .accessibilityElement(children: .combine)
    }
}

#Preview {
    TVPanel {
        TVCardText(text: "Something to read")
    }
    .padding(80)
}
#endif
