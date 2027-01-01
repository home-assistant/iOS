#if os(tvOS)
import SwiftUI

/// What is behind a dashboard: the theme's page colour, to the edges of the screen.
struct TVDashboardBackground: View {
    @Environment(\.dashboardTheme) private var theme

    var body: some View {
        theme.color(.background)
            .ignoresSafeArea()
    }
}

#Preview {
    TVDashboardBackground()
}
#endif
