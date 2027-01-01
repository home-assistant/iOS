import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The background a view is given, behind nothing, over the fields that change it
/// (`hui-view-background-editor`). A view without one shows the page of its theme.
struct DashboardConfigBackgroundPreview: View {
    @EnvironmentObject private var context: DashboardContext
    let view: HADashboardValue

    private static let height: CGFloat = 160

    var body: some View {
        let parsed = HADashboardParser.view(from: view)
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: Self.height)
            .dashboardPageBackground(parsed.background, context: context)
            .dashboardTheme(parsed.theme)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf)
                    .strokeBorder(Color(uiColor: .separator))
            }
            .accessibilityHidden(true)
    }
}

#Preview {
    DashboardConfigBackgroundPreview(view: ["background": "linear-gradient(red, blue)"])
        .padding()
        .dashboardConfigPreview([:])
}
