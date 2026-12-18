import Shared
import SwiftUI

/// The icon a dashboard's view was given, as the frontend shows on its tab. Nothing for a view
/// without one.
struct NativeDashboardViewIcon: View {
    let view: NativeDashboardViewChoice
    var size: CGFloat = 20

    var body: some View {
        if let icon = view.icon, !icon.isEmpty {
            Image(
                uiImage: MaterialDesignIcons(serversideValueNamed: icon, fallback: .viewDashboardIcon)
                    .image(ofSize: CGSize(width: size, height: size), color: .label)
            )
            .renderingMode(.template)
            .accessibilityHidden(true)
        }
    }
}

#Preview {
    NativeDashboardViewIcon(view: NativeDashboardViewChoice(DashboardPreviewFixtures.overview))
}
