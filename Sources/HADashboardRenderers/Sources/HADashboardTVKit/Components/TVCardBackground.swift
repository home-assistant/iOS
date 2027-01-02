#if os(tvOS)
import SwiftUI

/// What a card is drawn on: the theme's card colour and, on a light theme, whose cards are nearly the colour
/// of the page, the thin line the frontend puts around them.
struct TVCardBackground: View {
    @Environment(\.dashboardTheme) private var theme

    /// The card's own colour. `nil` for the theme's.
    var fill: Color?
    var cornerRadius = TVDashboardMetrics.cornerRadius

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        shape
            .fill(fill ?? theme.color(.card))
            .overlay {
                if !theme.isDark {
                    shape.strokeBorder(theme.color(.divider), lineWidth: 2)
                }
            }
    }
}

#Preview {
    TVCardBackground()
        .frame(width: 400, height: 116)
        .padding(80)
}
#endif
