import Shared
import SwiftUI

/// The icon a dashboard's view was given, as the frontend shows on its tab. Nothing for a view
/// without one.
struct NativeDashboardViewIcon: View {
    let view: DashboardViewChoice
    var size: CGFloat = 20

    var body: some View {
        if let icon = view.icon, !icon.isEmpty {
            MaterialDesignIconsImage.templateImage(
                icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .viewDashboardIcon),
                size: size
            )
            .accessibilityHidden(true)
        }
    }
}

#Preview {
    NativeDashboardViewIcon(view: DashboardViewChoice(DashboardPreviewFixtures.overview))
}
