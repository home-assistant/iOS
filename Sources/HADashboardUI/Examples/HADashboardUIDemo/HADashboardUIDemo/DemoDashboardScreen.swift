import HADashboardUI
import SwiftUI

/// One view of the dashboard, drawn by the renderer as the app draws it, on the dashboard's
/// background.
struct DemoDashboardScreen: View {
    let view: HADashboardView

    var body: some View {
        DashboardViewScreen(view: view)
            .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
            .navigationTitle(view.title ?? view.path?.capitalized ?? "")
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        DemoDashboardScreen(view: DashboardPreviewFixtures.overview)
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
